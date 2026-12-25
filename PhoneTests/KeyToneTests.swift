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
            XCTAssertEqual(player.duration, 0.11, accuracy: 0.005)
            XCTAssertEqual(player.numberOfChannels, 1)
        }
    }
}
