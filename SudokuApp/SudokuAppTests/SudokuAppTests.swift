@testable import SudokuApp
import XCTest

final class HomeScreenTests: XCTestCase {
    func testTitleIsSudoku() {
        XCTAssertEqual(HomeCopy.title, "数独")
    }

    func testMessageIsNewIntro() {
        XCTAssertEqual(HomeCopy.message, "先选一个棋盘，再选难度，然后点一道题开始吧！")
    }
}
