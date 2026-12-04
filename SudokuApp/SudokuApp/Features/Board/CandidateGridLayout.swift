/// 候选数小格的排列。按棋盘边长算行列，4×4 用 2×2，5×5 用 3 列 2 行，9×9 仍是 3×3。
struct CandidateGridLayout: Equatable {
    let boardSize: Int
    let columns: Int
    let rows: Int

    /// 按边长算列数（向上取整的平方根）和行数。
    init(boardSize: Int) {
        let safeSize = max(boardSize, 1)
        let columnCount = Int(Double(safeSize).squareRoot().rounded(.up))
        self.boardSize = safeSize
        columns = columnCount
        rows = (safeSize + columnCount - 1) / columnCount
    }

    /// 数字在第几行第几列（从 0 开始）；超出棋盘范围返回 nil。
    func cell(for digit: Int) -> (row: Int, column: Int)? {
        guard digit >= 1, digit <= boardSize else {
            return nil
        }
        let index = digit - 1
        return (row: index / columns, column: index % columns)
    }

    /// 某行某列放的是哪个数字；多出来的空格返回 nil。
    func digit(atRow row: Int, column: Int) -> Int? {
        guard row >= 0, row < rows, column >= 0, column < columns else {
            return nil
        }
        let digit = row * columns + column + 1
        return digit <= boardSize ? digit : nil
    }

    /// 某格要显示的候选数字；候选里没有就返回空串。
    func text(atRow row: Int, column: Int, candidates: Set<Int>) -> String {
        guard let digit = digit(atRow: row, column: column), candidates.contains(digit) else {
            return ""
        }
        return String(digit)
    }
}
