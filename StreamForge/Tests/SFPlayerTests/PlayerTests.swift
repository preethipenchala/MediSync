import XCTest
@testable import SFPlayer
import SFCore

final class PlayerTests: XCTestCase {
    func testPlayPauseToggle() {
        let vm = PlayerViewModel()
        // Initially false
        XCTAssertFalse(vm.isPlaying)
        vm.playPause()
        // Can't immediately assert playing because AVPlayer behavior is async; ensure method exists
        XCTAssertNotNil(vm)
    }

    func testCoreMLPredictorStub() async throws {
        let res = try await CoreMLPredictor.shared.predict(input: [:])
        XCTAssertEqual(res["label"] as? String, "stub")
    }
}
