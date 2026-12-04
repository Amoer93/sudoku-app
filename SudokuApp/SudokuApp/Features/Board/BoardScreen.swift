import SudokuEngine
import SwiftUI

/// 一局棋盘：选格、输入、冲突高亮、撤销和全解。
/// 视图会被父视图反复重建，所以 ViewModel 只在第一次出现时创建一次，
/// 避免每次 init 都新建模型、在主线程多算一次 `conflicts`。
struct BoardScreen: View {
    let preset: BoardPreset
    /// 指定题目（如拍照导入）；为空就用内置题
    let puzzle: SamplePuzzle?
    let notice: ImportNotice?
    /// 题来自题库时的条目；用来在顶部显示「先猜一猜」，为空就不显示
    let bankEntry: PuzzleBankEntry?
    let engine: any SudokuBoardEngine
    // 预览和测试没有注入进度时为空，不存也不恢复
    @Environment(PuzzleProgressModel.self) private var progress: PuzzleProgressModel?
    @State private var model: BoardViewModel?
    @State private var autosave: BoardSessionAutosave?
    @State private var banner = ImportBannerState()
    @State private var existingPuzzle: SamplePuzzle?
    @State private var isExistingShown = false

    init(
        preset: BoardPreset,
        puzzle: SamplePuzzle? = nil,
        notice: ImportNotice? = nil,
        bankEntry: PuzzleBankEntry? = nil,
        engine: any SudokuBoardEngine = EngineBoardAdapter()
    ) {
        self.preset = preset
        self.puzzle = puzzle
        self.notice = notice
        self.bankEntry = bankEntry
        self.engine = engine
    }

    var body: some View {
        content
            .overlay(alignment: .top) {
                if let current = banner.notice {
                    ImportNoticeBanner(notice: current, onOpenExisting: openExisting, onDismiss: banner.dismiss)
                }
            }
            .animation(.default, value: banner.notice)
            .onChange(of: notice) { _, newNotice in
                // 入库在后台做，提示可能在棋盘出现之后才到
                if let newNotice {
                    banner.show(newNotice)
                }
            }
            .navigationDestination(isPresented: $isExistingShown) {
                if let existingPuzzle {
                    BoardScreen(preset: .nine, puzzle: existingPuzzle)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if let model {
            BoardContentView(model: model, bankEntry: bankEntry, identity: progressIdentity, autosave: autosave)
        } else {
            ProgressView()
                .onAppear {
                    // 只建一次；之后父视图重建不会再进这里
                    let start = puzzle ?? FixtureLibrary.puzzle(for: preset)
                    let launch = BoardSessionLauncher.start(
                        title: preset.title, puzzle: start, identity: progressIdentity,
                        progress: progress, engine: engine
                    )
                    model = launch.model
                    autosave = launch.autosave
                    if let shown = notice ?? launch.lostNotice {
                        banner.show(shown)
                    }
                }
        }
    }

    private func openExisting() {
        Task {
            existingPuzzle = await banner.existingPuzzle()
            banner.dismiss()
            isExistingShown = existingPuzzle != nil
        }
    }
}

/// 棋盘主体，持有已经创建好的 ViewModel。
private struct BoardContentView: View {
    @Bindable var model: BoardViewModel
    let bankEntry: PuzzleBankEntry?
    /// 要记进度的题；拍照导入等不记的题为空
    let identity: ProgressPuzzleIdentity?
    /// 自动存档；没有身份或没有进度模型时为空
    let autosave: BoardSessionAutosave?
    // 预览和测试没有注入进度时为空，什么都不记
    @Environment(PuzzleProgressModel.self) private var progress: PuzzleProgressModel?
    // 后台评级完成后才变 true
    @State private var needsTrial = false

    var body: some View {
        BoardWideLayout(model: model, showsTrialTag: needsTrial, onClearAll: clearEntries)
            .background(AppTheme.pageBackground.ignoresSafeArea())
            .navigationTitle(model.title)
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await model.refreshSolutionCount()
            }
            .task {
                if let bankEntry {
                    needsTrial = await TrialTagCache.shared.needsTrial(for: bankEntry)
                }
            }
            .onAppear {
                if let identity {
                    // 只有内置题才占难度档位；导入的题不带难度，免得挤掉同一档内置题的 ▶
                    let difficulty = bankEntry?.source == .builtin ? identity.difficulty : nil
                    progress?.setLastPlayed(id: identity.id, difficulty: difficulty, size: identity.size)
                    model.onPlayerCompleted = {
                        progress?.markCompleted(id: identity.id)
                        autosave?.clear()
                    }
                }
            }
            .autosaving(autosave, model: model)
    }

    private func clearEntries() {
        model.clearUserEntries()
        // 提示文案是 .cleared 才说明真的清掉了；这时存档也一起删
        if model.notice == .cleared {
            autosave?.clear()
        }
    }

}

#Preview {
    NavigationStack {
        // 预览用替身引擎，不跑真求解
        BoardScreen(preset: .four, engine: FixtureBoardEngine())
    }
}
