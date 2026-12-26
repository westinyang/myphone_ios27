import AVFoundation
import Foundation

/// Key tones use the active audio session's (media) output volume. The system
/// Phone routes its tones differently, but the public system-sound API cannot
/// stop smoothly; this controlled player gives a clean attack and tail.
@MainActor
final class KeyTonePlayer {
    static let shared = KeyTonePlayer()

    /// A quick tap keeps the fuller release tail heard before; a held key
    /// tone stops after 1.0 s.
    static let minimumToneDuration: TimeInterval = 0.22
    static let maximumToneDuration: TimeInterval = 1.0

    private var players: [DialKey: AVAudioPlayer] = [:]
    private var activeKey: DialKey?
    private var activePlayer: AVAudioPlayer?
    private var pressStartedAt: Date?
    private var releaseTask: Task<Void, Never>?
    private var didConfigureSession = false

    private init() {}

    /// Build all twelve player buffers before the first touch. Activate the
    /// audio session once here instead of on every key press: the per-touch
    /// setActive/prepare calls caused the press spring to miss frames.
    func prepare() {
        reactivateSession()
        for key in DialKey.allCases {
            _ = player(for: key)
        }
    }

    /// Call when the app becomes active again. Keeping activation out of
    /// touch-down leaves only the fast currentTime/play calls on the press path.
    func reactivateSession() {
        configureSessionIfNeeded()
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    /// Starts the DTMF tone at touch-down on the media output-volume route.
    func press(_ key: DialKey) {
        releaseTask?.cancel()
        releaseTask = nil

        if let activePlayer {
            activePlayer.pause()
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
        player.play()
    }

    /// Releases the current key. A minimum ring time keeps very fast taps
    /// audible; an early release fades the remaining tone instead of clicking.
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

            // Pause keeps the preloaded player resources warm for the next
            // tap; stop() released them and made every key re-prepare. Reset
            // the playhead for the next press while the player is silent.
            player.pause()
            player.currentTime = 0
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

            // Keep the original clean two-sine timbre and use the full scale.
            // The caller can raise the media volume to match the Phone app.
            let value = max(-1, min(1, wave * envelope))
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
