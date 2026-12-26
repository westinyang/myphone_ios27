import AVFoundation
import Dispatch
import Foundation

/// Key tones use the active audio session's (media) output volume. All
/// AVAudioPlayer work runs on a serial audio queue so stopping, fading and
/// starting the next tone never sit on the main thread during a key spring.
@MainActor
final class KeyTonePlayer {
    static let shared = KeyTonePlayer()

    /// A quick tap keeps the fuller release tail heard before; a held key
    /// tone stops after 1.0 s.
    nonisolated static let minimumToneDuration: TimeInterval = 0.22
    nonisolated static let maximumToneDuration: TimeInterval = 1.0

    private let engine = ToneEngine()
    private var didConfigureSession = false

    private init() {}

    /// Build all twelve players on the audio queue before the first touch.
    /// Activate the audio session here instead of on every key press.
    func prepare() {
        configureSessionIfNeeded()
        try? AVAudioSession.sharedInstance().setActive(true)
        engine.prepare()
    }

    /// Call when the app becomes active again. Keeping activation out of
    /// touch-down leaves only tiny queue submissions on the press path.
    func reactivateSession() {
        configureSessionIfNeeded()
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func press(_ key: DialKey) {
        engine.press(key)
    }

    func release(_ key: DialKey) {
        engine.release(key)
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

    nonisolated static func makeToneData(for key: DialKey) -> Data? {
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

    nonisolated private static func frequencies(for key: DialKey) -> (low: Double, high: Double) {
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

/// Owns all player state and performs every AVAudioPlayer call on one serial
/// queue. The main actor only submits the press/release event.
private final class ToneEngine: @unchecked Sendable {
    private let queue = DispatchQueue(
        label: "com.myphone.ios27.keytone",
        qos: .userInteractive
    )
    private var players: [DialKey: AVAudioPlayer] = [:]
    private var activeKey: DialKey?
    private var activePlayer: AVAudioPlayer?
    private var pressStartedAt: Date?
    private var pressSequence: UInt64 = 0
    private let minimumToneDuration = KeyTonePlayer.minimumToneDuration

    func prepare() {
        queue.async { [weak self] in
            guard let self, self.players.isEmpty else { return }
            for key in DialKey.allCases {
                guard let data = KeyTonePlayer.makeToneData(for: key),
                      let player = try? AVAudioPlayer(data: data)
                else {
                    continue
                }
                player.volume = 1
                player.prepareToPlay()
                self.players[key] = player
            }
        }
    }

    func press(_ key: DialKey) {
        queue.async { [weak self] in
            guard let self else { return }

            if let activePlayer = self.activePlayer {
                activePlayer.pause()
                activePlayer.volume = 1
            }

            guard let player = self.players[key] else {
                self.activeKey = nil
                self.activePlayer = nil
                self.pressStartedAt = nil
                return
            }

            self.pressSequence &+= 1
            self.activeKey = key
            self.activePlayer = player
            self.pressStartedAt = Date()
            player.currentTime = 0
            player.volume = 1
            player.play()
        }
    }

    func release(_ key: DialKey) {
        queue.async { [weak self] in
            guard let self,
                  self.activeKey == key,
                  let pressStartedAt = self.pressStartedAt
            else {
                return
            }

            let elapsed = Date().timeIntervalSince(pressStartedAt)
            let delay = max(0, self.minimumToneDuration - elapsed)
            let sequence = self.pressSequence

            self.queue.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self,
                      self.pressSequence == sequence,
                      self.activeKey == key,
                      let player = self.activePlayer
                else {
                    return
                }

                // Early release fades instead of clicking. Pause keeps the
                // preloaded player resources warm; reset the playhead for the
                // next press and clear ownership only if no newer press came in.
                player.setVolume(0, fadeDuration: 0.015)
                self.queue.asyncAfter(deadline: .now() + 0.020) { [weak self] in
                    guard let self,
                          self.pressSequence == sequence,
                          self.activeKey == key,
                          let player = self.activePlayer
                    else {
                        return
                    }

                    player.pause()
                    player.currentTime = 0
                    player.volume = 1
                    self.activeKey = nil
                    self.activePlayer = nil
                    self.pressStartedAt = nil
                }
            }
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
