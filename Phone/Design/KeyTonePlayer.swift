import AVFoundation
import Foundation

@MainActor
final class KeyTonePlayer {
    static let shared = KeyTonePlayer()

    /// A quick tap still rings briefly; a held key tone stops after 1.2 s,
    /// within the 1–1.5 s that the native keypad was observed to sustain.
    static let minimumToneDuration: TimeInterval = 0.11
    static let maximumToneDuration: TimeInterval = 1.2

    private var players: [DialKey: AVAudioPlayer] = [:]
    private var activeKey: DialKey?
    private var activePlayer: AVAudioPlayer?
    private var pressStartedAt: Date?
    private var releaseTask: Task<Void, Never>?
    private var didConfigureSession = false

    private init() {}

    /// Build all twelve player buffers before the first touch. This keeps the
    /// tone synchronous with input on the very first key press.
    func prepare() {
        configureSessionIfNeeded()
        for key in DialKey.allCases {
            _ = player(for: key)
        }
    }

    /// Starts the DTMF tone at touch-down. The input model is updated by the
    /// caller at the same moment.
    func press(_ key: DialKey) {
        configureSessionIfNeeded()
        try? AVAudioSession.sharedInstance().setActive(true)

        releaseTask?.cancel()
        releaseTask = nil

        if let activePlayer {
            activePlayer.stop()
            activePlayer.volume = 1
        }

        guard let player = player(for: key) else {
            activeKey = nil
            activePlayer = nil
            pressStartedAt = nil
            return
        }

        activeKey = key
        activePlayer = player
        pressStartedAt = Date()
        player.currentTime = 0
        player.volume = 1
        player.prepareToPlay()
        player.play()
    }

    /// Releases the current key. A minimum ring time keeps very fast taps
    /// audible; an early release fades the remaining loop instead of clicking.
    func release(_ key: DialKey) {
        guard activeKey == key,
              let player = activePlayer,
              let pressStartedAt
        else {
            return
        }

        let elapsed = Date().timeIntervalSince(pressStartedAt)
        let remaining = max(0, Self.minimumToneDuration - elapsed)
        let playerID = ObjectIdentifier(player)
        releaseTask?.cancel()
        releaseTask = Task { @MainActor [weak self] in
            if remaining > 0 {
                try? await Task.sleep(nanoseconds: UInt64(remaining * 1_000_000_000))
            }
            guard let self, !Task.isCancelled,
                  let active = self.activePlayer,
                  ObjectIdentifier(active) == playerID
            else {
                return
            }

            player.setVolume(0, fadeDuration: 0.015)
            try? await Task.sleep(for: .milliseconds(20))
            guard !Task.isCancelled,
                  let active = self.activePlayer,
                  ObjectIdentifier(active) == playerID
            else {
                return
            }

            player.stop()
            player.volume = 1
            self.activePlayer = nil
            self.activeKey = nil
            self.pressStartedAt = nil
            self.releaseTask = nil
        }
    }

    private func configureSessionIfNeeded() {
        guard !didConfigureSession else { return }
        didConfigureSession = true
        try? AVAudioSession.sharedInstance().setCategory(
            .ambient,
            mode: .default,
            options: [.mixWithOthers]
        )
    }

    private func player(for key: DialKey) -> AVAudioPlayer? {
        if let existing = players[key] {
            return existing
        }
        guard let data = Self.makeToneData(for: key),
              let player = try? AVAudioPlayer(data: data)
        else {
            return nil
        }
        player.volume = 1
        player.prepareToPlay()
        players[key] = player
        return player
    }

    static func makeToneData(for key: DialKey) -> Data? {
        let sampleRate = 44_100.0
        let duration = maximumToneDuration
        let frameCount = Int(sampleRate * duration)
        let frequencies = Self.frequencies(for: key)

        var samples = [Int16]()
        samples.reserveCapacity(frameCount)
        for frame in 0..<frameCount {
            let time = Double(frame) / sampleRate
            let fadeIn = min(1.0, time / 0.004)
            let fadeOut = min(1.0, (duration - time) / 0.03)
            let envelope = max(0, min(fadeIn, fadeOut))
            let wave = (sin(2 * .pi * frequencies.low * time)
                + sin(2 * .pi * frequencies.high * time)) / 2

            // Full-scale output with mild soft limiting raises the RMS and
            // perceived loudness while keeping the two DTMF frequencies
            // intact. The previous 0.33 sine peak was roughly 8–11 dB quieter.
            let drive = 2.0
            let shaped = tanh(wave * drive) / tanh(drive)
            let value = max(-1, min(1, shaped * envelope))
            samples.append(Int16(value * Double(Int16.max)))
        }

        var data = Data()
        data.appendASCII("RIFF")
        data.appendUInt32LE(UInt32(36 + samples.count * 2))
        data.appendASCII("WAVE")
        data.appendASCII("fmt ")
        data.appendUInt32LE(16)
        data.appendUInt16LE(1)
        data.appendUInt16LE(1)
        data.appendUInt32LE(UInt32(sampleRate))
        data.appendUInt32LE(UInt32(sampleRate) * 2)
        data.appendUInt16LE(2)
        data.appendUInt16LE(16)
        data.appendASCII("data")
        data.appendUInt32LE(UInt32(samples.count * 2))
        for sample in samples {
            data.appendUInt16LE(UInt16(bitPattern: sample))
        }
        return data
    }

    private static func frequencies(for key: DialKey) -> (low: Double, high: Double) {
        switch key {
        case .one: return (697, 1209)
        case .two: return (697, 1336)
        case .three: return (697, 1477)
        case .four: return (770, 1209)
        case .five: return (770, 1336)
        case .six: return (770, 1477)
        case .seven: return (852, 1209)
        case .eight: return (852, 1336)
        case .nine: return (852, 1477)
        case .star: return (941, 1209)
        case .zero: return (941, 1336)
        case .hash: return (941, 1477)
        }
    }
}

private extension Data {
    mutating func appendASCII(_ string: String) {
        append(contentsOf: string.utf8)
    }

    mutating func appendUInt16LE(_ value: UInt16) {
        var littleEndian = value.littleEndian
        Swift.withUnsafeBytes(of: &littleEndian) { buffer in
            append(contentsOf: buffer)
        }
    }

    mutating func appendUInt32LE(_ value: UInt32) {
        var littleEndian = value.littleEndian
        Swift.withUnsafeBytes(of: &littleEndian) { buffer in
            append(contentsOf: buffer)
        }
    }
}
