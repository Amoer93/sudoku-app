@testable import SudokuApp
import XCTest

final class CandidateGridLayoutTests: XCTestCase {
    func testFourByFourUsesTwoByTwo() {
        let layout = CandidateGridLayout(boardSize: 4)
        XCTAssertEqual(layout.columns, 2)
        XCTAssertEqual(layout.rows, 2)
        XCTAssertEqual(layout.cell(for: 1)?.row, 0)
        XCTAssertEqual(layout.cell(for: 1)?.column, 0)
        XCTAssertEqual(layout.cell(for: 4)?.row, 1)
        XCTAssertEqual(layout.cell(for: 4)?.column, 1)
    }

    func testFiveByFiveUsesThreeColumnsAndLeavesExtraCellEmpty() {
        let layout = CandidateGridLayout(boardSize: 5)
        XCTAssertEqual(layout.columns, 3)
        XCTAssertEqual(layout.rows, 2)
        XCTAssertEqual(layout.cell(for: 3)?.row, 0)
        XCTAssertEqual(layout.cell(for: 3)?.column, 2)
        XCTAssertEqual(layout.cell(for: 4)?.row, 1)
        XCTAssertEqual(layout.cell(for: 4)?.column, 0)
        XCTAssertNil(layout.digit(atRow: 1, column: 2))
    }

    func testNineByNineKeepsThreeByThree() {
        let layout = CandidateGridLayout(boardSize: 9)
        XCTAssertEqual(layout.columns, 3)
        XCTAssertEqual(layout.rows, 3)
        XCTAssertEqual(layout.cell(for: 5)?.row, 1)
        XCTAssertEqual(layout.cell(for: 5)?.column, 1)
        XCTAssertEqual(layout.cell(for: 9)?.row, 2)
        XCTAssertEqual(layout.cell(for: 9)?.column, 2)
    }

    func testDigitsOutsideBoardAndCandidateText() {
        let layout = CandidateGridLayout(boardSize: 5)
        XCTAssertNil(layout.cell(for: 0))
        XCTAssertNil(layout.cell(for: 6))
        XCTAssertEqual(layout.text(atRow: 0, column: 0, candidates: [1, 3]), "1")
        XCTAssertEqual(layout.text(atRow: 0, column: 0, candidates: [2]), "")
        XCTAssertEqual(layout.text(atRow: 1, column: 2, candidates: [6]), "")
    }
}
