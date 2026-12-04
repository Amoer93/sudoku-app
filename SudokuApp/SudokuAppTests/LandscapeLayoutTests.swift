import Foundation
@testable import SudokuApp
import XCTest

final class LandscapeLayoutTests: XCTestCase {
    func testOnlyLandscapeOrientationNamesAreSupported() {
        let names = Set(AppOrientation.supportedNames)
        XCTAssertEqual(names, Set(["UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"]))
        XCTAssertFalse(names.contains("UIInterfaceOrientationPortrait"))
        XCTAssertFalse(names.contains("UIInterfaceOrientationPortraitUpsideDown"))
    }

    func testAppBundleInfoPlistOnlyAllowsLandscape() {
        let info = Bundle.main.infoDictionary ?? [:]
        let keys = [
            "UISupportedInterfaceOrientations",
            "UISupportedInterfaceOrientations~iphone",
            "UISupportedInterfaceOrientations~ipad"
        ]
        var checked = 0
        for key in keys {
            guard let values = info[key] as? [String] else {
                continue
            }
            XCTAssertEqual(Set(values), Set(AppOrientation.supportedNames))
            checked += 1
        }
        XCTAssertGreaterThan(checked, 0)
    }

    func testMoreAndSolveConfirmationCopy() {
        XCTAssertEqual(BoardCopy.autoSolve, "全解")
        XCTAssertEqual(BoardCopy.more, "更多")
        XCTAssertEqual(BoardCopy.moreHint, "重做、清空、全解和显示开关都在这里。")
        XCTAssertEqual(BoardCopy.solveConfirmMessage, "全解会把答案都填上，这就不算你自己做完啦。确定要看答案吗？")
        XCTAssertEqual(BoardCopy.solveConfirm, "看答案")
        XCTAssertEqual(BoardCopy.solveCancel, "先不了")
    }
}
