import Foundation
import Combine

enum Screen {
    case launch
    case editor
    case projects
    case archive
    case search
    case settings
    case stats
}

@MainActor
final class AppState: ObservableObject {
    let fileStore = FileStore()

    @Published var screen: Screen = .launch

    @Published var currentMode: WritingMode = .freewrite
    @Published var currentProject: String?
    @Published var currentText: String = ""
    @Published var currentFileURL: URL?
    @Published var lastSaved: Date?

    @Published var dailyGoal: Int = 1000
    @Published var focusGoal: Int = 250

    @Published var todayTotal: Int = 0
    @Published var todayFocus: Int = 0

    private var saveTimer: Timer?
    private var lastProcessedWeekStart: Date?

    init() {
        refreshTodayCounts()
        if !fileStore.isConfigured {
            screen = .launch
        }
    }

    func refreshTodayCounts() {
        let counts = fileStore.todayCounts()
        todayTotal = counts.total
        todayFocus = counts.focus
    }

    func startWriting(mode: WritingMode, project: String? = nil) {
        saveCurrentFile()
        currentMode = mode
        currentProject = project
        guard let (url, content) = fileStore.loadOrCreate(
            mode: mode,
            project: project,
            dailyGoal: dailyGoal,
            focusGoal: focusGoal
        ) else { return }
        currentFileURL = url
        let (_, body) = FrontMatter.parse(content)
        currentText = body
        lastSaved = Date()
        screen = .editor
        refreshTodayCounts()

        // Auto-generate weekly summary if entering a new week
        let currentWeekStart = fileStore.mondayOfWeek()
        if lastProcessedWeekStart == nil || lastProcessedWeekStart != currentWeekStart {
            _ = fileStore.generateWeeklySummary(mode: mode, project: project)
            lastProcessedWeekStart = currentWeekStart
        }
    }

    func switchMode(to mode: WritingMode, project: String? = nil) {
        startWriting(mode: mode, project: project)
    }

    func textDidChange() {
        saveTimer?.invalidate()
        saveTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.saveCurrentFile()
            }
        }
    }

    func saveCurrentFile() {
        guard let url = currentFileURL else { return }
        let front = FrontMatter(
            date: FileStore.dayFormatter.string(from: Date()),
            mode: currentMode,
            project: currentMode == .project ? currentProject : nil,
            dailyGoal: dailyGoal,
            focusGoal: currentMode == .project ? focusGoal : nil
        )
        let content = front.render() + currentText
        fileStore.save(content, to: url)
        lastSaved = Date()
        refreshTodayCounts()
    }

    func returnToLaunch() {
        saveCurrentFile()
        screen = .launch
    }
}
