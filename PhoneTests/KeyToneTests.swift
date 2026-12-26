import AVFoundation
import AudioToolbox
import XCTest
@testable import MyPhone

final class KeyToneTests: XCTestCase {
    @MainActor
    func testEveryKeyHasAPlayableDTMFTone() throws {
        for key in DialKey.allCases {
            let data = try XCTUnwrap(KeyTonePlayer.makeToneData(for: key))
            XCTAssertEqual(String(decoding: data.prefix(4), as: UTF8.self), "RIFF")
            XCTAssertEqual(String(decoding: data.dropFirst(8).prefix(4), as: UTF8.self), "WAVE")

            let player = try AVAudioPlayer(data: data)
            XCTAssertEqual(player.duration, KeyTonePlayer.maximumToneDuration, accuracy: 0.005)
            XCTAssertEqual(player.numberOfChannels, 1)

            let bytes = Array(data.dropFirst(44))
            var peak: Int16 = 0
            var sumSquares = 0.0
            var sampleCount = 0
            for offset in stride(from: 0, to: bytes.count - 1, by: 2) {
                let bits = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
                let sample = Int16(bitPattern: bits)
                peak = max(peak, sample)
                sumSquares += Double(sample) * Double(sample)
                sampleCount += 1
            }
            XCTAssertEqual(
                Double(peak) / Double(Int16.max),
                KeyTonePlayer.tonePeakAmplitude,
                accuracy: 0.002,
                "Tone should match Apple's 0.5 full-scale peak"
            )
            let rms = sqrt(sumSquares / Double(sampleCount)) / Double(Int16.max)
            XCTAssertEqual(rms, 0.25, accuracy: 0.01, "Tone must remain a clean, unclipped dual sine")
        }

        XCTAssertEqual(KeyTonePlayer.minimumToneDuration, 0.11)
        XCTAssertEqual(KeyTonePlayer.maximumToneDuration, 1.0)
    }

    @MainActor
    func testGeneratedToneCanBeRegisteredAsASystemSound() throws {
        let data = try XCTUnwrap(KeyTonePlayer.makeToneData(for: .five))
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("key-tone-test-\(UUID().uuidString).wav")
        try data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        var soundID: SystemSoundID = 0
        XCTAssertEqual(
            AudioServicesCreateSystemSoundID(url as CFURL, &soundID),
            kAudioServicesNoError
        )
        XCTAssertNotEqual(soundID, 0)
        AudioServicesDisposeSystemSoundID(soundID)
    }
}
