import AVFoundation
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
            for offset in stride(from: 0, to: bytes.count - 1, by: 2) {
                let bits = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
                peak = max(peak, Int16(bitPattern: bits))
            }
            XCTAssertGreaterThan(Int(peak), 32_000, "Tone should use full-scale output")
        }

        XCTAssertEqual(KeyTonePlayer.minimumToneDuration, 0.11)
        XCTAssertEqual(KeyTonePlayer.maximumToneDuration, 1.2)
    }
}
