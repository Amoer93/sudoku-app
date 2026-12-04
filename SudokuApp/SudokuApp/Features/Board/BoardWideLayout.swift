import SwiftUI

/// 横屏对局布局：左边大棋盘，右边数字键和常用按钮，其余功能收进「更多」。
struct BoardWideLayout: View {
    @Bindable var model: BoardViewModel
    let showsTrialTag: Bool
    let onClearAll: () -> Void

    @AppStorage("showCandidates") private var showCandidates = false
    @AppStorage(BoardHighlightStyle.storageKey) private var highlightPeers = BoardHighlightStyle.defaultEnabled
    @State private var isConfirmingSolve = false

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            board
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            ScrollView {
                sidePanel
            }
            .scrollIndicators(.hidden)
            .frame(width: 300)
        }
        .padding()
        .confirmationDialog(BoardCopy.autoSolve, isPresented: $isConfirmingSolve, titleVisibility: .visible) {
            Button(BoardCopy.solveConfirm) {
                Task {
                    await model.autoSolve()
                }
            }
            Button(BoardCopy.solveCancel, role: .cancel) {}
        } message: {
            Text(BoardCopy.solveConfirmMessage)
        }
    }

    private var board: some View {
        BoardGridView(
            rules: model.rules,
            cells: model.cellStates(showingCandidates: showCandidates, highlightingPeers: highlightPeers)
        ) { index in
            model.select(index: index)
        }
        .opacity(model.isSolving ? 0.55 : 1)
        .allowsHitTesting(!model.isSolving)
    }

    private var sidePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            if showsTrialTag {
                TrialTagView()
            }
            // 解数说明不再常驻；冲突、无解和操作反馈仍然显示在状态行
            Text(model.statusText)
                .font(.subheadline)
                .foregroundStyle(model.statusIsWarning ? Color.red : Color.secondary)
                .fixedSize(horizontal: false, vertical: true)
            layerButtons
            NumberPadView(
                size: model.rules.size,
                isEnabled: model.canEnter,
                disabledDigits: model.disabledValues,
                onDigit: { digit in model.enter(digit) },
                onClear: { model.clearSelected() }
            )
            actionRow
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 「试一试 / 不试了」和层数说明；0 层不显示说明。
    private var layerButtons: some View {
        VStack(alignment: .leading, spacing: 6) {
            if model.currentLayerDepth > 0 {
                Text(BoardCopy.layerStatus(model.currentLayerDepth))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            HStack(spacing: 8) {
                LayerCapsuleButton(
                    title: BoardCopy.startLayer,
                    systemImage: "square.3.layers.3d",
                    hint: BoardCopy.startLayerHint,
                    isEnabled: model.canStartLayer
                ) { model.startLayer() }
                LayerCapsuleButton(
                    title: BoardCopy.rollbackLayer,
                    systemImage: "arrow.uturn.backward.circle",
                    hint: BoardCopy.rollbackLayerHint,
                    isEnabled: model.canRollbackLayer
                ) { model.rollbackLayer() }
            }
        }
    }

    /// 撤销、提示和「更多」并排；每个按钮都至少 44pt 高。
    private var actionRow: some View {
        HStack(spacing: 8) {
            BoardActionButton(
                title: BoardCopy.undo,
                systemImage: "arrow.uturn.backward",
                hint: BoardCopy.undoHint,
                isEnabled: model.canUndo
            ) { model.undo() }
            BoardActionButton(
                title: BoardCopy.hint,
                systemImage: "lightbulb",
                hint: BoardCopy.hintHint,
                isEnabled: !model.isSolving
            ) { model.showHint() }
            moreMenu
        }
    }

    /// 重做、清空、全解和三个显示开关都收在这里，界面不再铺满一行行开关。
    private var moreMenu: some View {
        Menu {
            Toggle(BoardCopy.showCandidates, isOn: $showCandidates)
                .accessibilityHint(BoardCopy.showCandidatesHint)
            Toggle(BoardCopy.highlightPeers, isOn: $highlightPeers)
                .accessibilityHint(BoardCopy.highlightPeersHint)
            Toggle(BoardCopy.autoFilter, isOn: $model.isAutoFilterOn)
                .accessibilityHint(BoardCopy.autoFilterHint)
            Divider()
            Button { model.redo() } label: { Label(BoardCopy.redo, systemImage: "arrow.uturn.forward") }
                .disabled(!model.canRedo)
            Button(action: onClearAll) { Label(BoardCopy.clearAll, systemImage: "eraser") }
                .disabled(!model.canClear)
            Button { isConfirmingSolve = true } label: { Label(BoardCopy.autoSolve, systemImage: "wand.and.stars") }
                .disabled(model.isSolving)
        } label: {
            VStack(spacing: 2) {
                Image(systemName: "ellipsis.circle")
                    .accessibilityHidden(true)
                Text(BoardCopy.more)
                    .font(.caption)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(AppTheme.pineGreen)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(AppTheme.raisedSurface, in: RoundedRectangle(cornerRadius: 8))
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .accessibilityLabel(BoardCopy.more)
        .accessibilityHint(BoardCopy.moreHint)
    }
}
