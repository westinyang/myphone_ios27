import AVFoundation
import Foundation

@MainActor
final class KeyTonePlayer {
    static let shared = KeyTonePlayer()

    private var players: [DialKey: AVAudioPlayer] = [:]
    private var didConfigureSession = false

    private init() {}

    func play(_ key: DialKey) {
        configureSessionIfNeeded()
        try? AVAudioSession.sharedInstance().setActive(true)

        let player: AVAudioPlayer?
        if let existing = players[key] {
            player = existing
        } else if let created = makePlayer(for: key) {
            players[key] = created
            player = created
        } else {
            player = nil
        }

        guard let player else { return }
        player.currentTime = 0
        player.play()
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

    private func makePlayer(for key: DialKey) -> AVAudioPlayer? {
        guard let data = Self.makeToneData(for: key),
              let player = try? AVAudioPlayer(data: data)
        else {
            return nil
        }
        player.volume = 1
        player.prepareToPlay()
        return player
    }

    static func makeToneData(for key: DialKey) -> Data? {
        let sampleRate = 44_100.0
        let duration = 0.11
        let frameCount = Int(sampleRate * duration)
        let frequencies = Self.frequencies(for: key)
        // The reference key tone is close to full digital scale. The previous
        // 0.33 amplitude was about 8 dB quieter at the same system volume.
        let amplitude = 0.9

        var samples = [Int16]()
        samples.reserveCapacity(frameCount)
        for frame in 0..<frameCount {
            let time = Double(frame) / sampleRate
            let fadeIn = min(1.0, time / 0.004)
            let fadeOut = min(1.0, (duration - time) / 0.012)
            let envelope = max(0, min(fadeIn, fadeOut))
            let wave = (sin(2 * .pi * frequencies.low * time)
                + sin(2 * .pi * frequencies.high * time)) / 2
            let value = max(-1, min(1, wave * amplitude * envelope))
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
