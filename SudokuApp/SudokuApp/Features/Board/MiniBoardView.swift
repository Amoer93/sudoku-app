import SwiftUI

/// 首页尺寸芯片里的迷你盘面，只画格子线，让人一眼看出是哪种棋盘。
struct MiniBoardView: View {
    let rules: Rules
    let tint: Color

    var body: some View {
        Canvas { context, size in
            drawLines(in: &context, size: size)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    /// 把横竖格子线画到迷你盘面上。
    private func drawLines(in context: inout GraphicsContext, size: CGSize) {
        guard rules.size > 0 else {
            return
        }
        let step = size.width / CGFloat(rules.size)
        for line in 0 ... rules.size {
            let offset = CGFloat(line) * step
            stroke(
                in: &context,
                from: CGPoint(x: offset, y: 0),
                to: CGPoint(x: offset, y: size.height),
                weight: BoardLines.verticalWeight(line: line, rules: rules)
            )
            stroke(
                in: &context,
                from: CGPoint(x: 0, y: offset),
                to: CGPoint(x: size.width, y: offset),
                weight: BoardLines.horizontalWeight(line: line, rules: rules)
            )
        }
    }

    /// 画一条线，宫线和外框更明显。
    private func stroke(
        in context: inout GraphicsContext,
        from start: CGPoint,
        to end: CGPoint,
        weight: BoardLineWeight
    ) {
        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        let color = weight == .hairline ? tint.opacity(0.45) : tint
        context.stroke(path, with: .color(color), lineWidth: lineWidth(weight))
    }

    /// 迷你盘面小，线宽比真棋盘收一点，免得糊在一起。
    private func lineWidth(_ weight: BoardLineWeight) -> CGFloat {
        switch weight {
        case .hairline:
            return 0.5
        case .frame:
            return 1.5
        case .box:
            return 1
        }
    }
}
