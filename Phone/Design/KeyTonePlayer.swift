import AudioToolbox
import Foundation

/// The system Phone keypad follows the Alerts & System Sounds volume rather
/// than the media volume. `AudioServicesPlaySystemSound` is the public API on
/// that route; `AVAudioPlayer` is deliberately not used for key tones.
@MainActor
final class KeyTonePlayer {
    static let shared = KeyTonePlayer()

    /// A quick tap still rings briefly; a held key tone stops after 1.0 s.
    static let minimumToneDuration: TimeInterval = 0.11
    static let maximumToneDuration: TimeInterval = 1.0
    /// Apple's extracted DTMF sample measures about 0.50 peak and
    /// 0.25 RMS (-12 dBFS). Full scale on the system-sound route clipped and
    /// was clearly louder than the Phone app, so match that reference level.
    static let tonePeakAmplitude: Double = 0.5

    private var fileURLs: [DialKey: URL] = [:]
    private var soundIDs: [DialKey: SystemSoundID] = [:]
    private var activeKey: DialKey?
    private var pressStartedAt: Date?
    private var releaseTask: Task<Void, Never>?
    private var didPrepare = false

    private init() {}

    func prepare() {
        guard !didPrepare else { return }
        didPrepare = true

        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("MyPhoneKeyTones", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        for key in DialKey.allCases {
            let fileURL = directory.appendingPathComponent(
                "\(key.accessibilityIdentifier).wav"
            )
            if let data = Self.makeToneData(for: key) {
                try? data.write(to: fileURL, options: .atomic)
                fileURLs[key] = fileURL
            }
            _ = soundID(for: key)
        }
    }

    /// Plays immediately at touch-down on the system-sound volume route.
    func press(_ key: DialKey) {
        releaseTask?.cancel()
        releaseTask = nil
        stopActiveSound()

        guard let id = soundID(for: key) else { return }
        activeKey = key
        pressStartedAt = Date()
        AudioServicesPlaySystemSound(id)
    }

    /// Stops at release. If the key was only touched briefly, let the tone
    /// finish the same 110 ms minimum before disposing the system sound.
    func release(_ key: DialKey) {
        guard activeKey == key, let pressStartedAt else { return }
        let elapsed = Date().timeIntervalSince(pressStartedAt)
        let remaining = max(0, Self.minimumToneDuration - elapsed)

        releaseTask?.cancel()
        releaseTask = Task { @MainActor [weak self] in
            if remaining > 0 {
                try? await Task.sleep(nanoseconds: UInt64(remaining * 1_000_000_000))
            }
            guard !Task.isCancelled, let self, self.activeKey == key else { return }
            self.stopActiveSound()
        }
    }

    private func stopActiveSound() {
        guard let key = activeKey else { return }
        activeKey = nil
        pressStartedAt = nil

        guard let id = soundIDs.removeValue(forKey: key) else { return }
        // Disposing is the only public way to end a System Sound early. The
        // fixed WAV remains on disk and is registered again for the next press.
        AudioServicesDisposeSystemSoundID(id)
    }

    private func soundID(for key: DialKey) -> SystemSoundID? {
        if let existing = soundIDs[key] {
            return existing
        }
        guard let url = fileURLs[key] else { return nil }
        var id: SystemSoundID = 0
        guard AudioServicesCreateSystemSoundID(url as CFURL, &id) == kAudioServicesNoError else {
            return nil
        }
        soundIDs[key] = id
        return id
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

            // Keep the original clean two-sine timbre at the same level as
            // Apple's DTMF sample instead of driving the system-sound route
            // into clipping.
            let value = max(-1, min(1, wave * envelope * Self.tonePeakAmplitude))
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
