import Foundation
import AppKit

struct WritingEntry: Identifiable {
    var id: String { url.path }
    let url: URL
    let mode: WritingMode
    let project: String?
    let date: String
    let wordCount: Int
    let modified: Date
}

struct ProjectStats: Identifiable {
    let id: String
    let name: String
    let totalWords: Int
    let entryCount: Int
    let lastWritten: Date?
    let averagePerEntry: Int
}

struct GoalProgress {
    let date: String
    let target: Int
    let actual: Int
    let metGoal: Bool
}

struct WeeklyStats {
    let weekStart: String
    let daysWritten: Int
    let totalWords: Int
    let averagePerDay: Int
}

struct WritingSession {
    let mode: WritingMode
    let project: String?
    let date: Date
}

@MainActor
final class FileStore: ObservableObject {
    @Published var rootURL: URL?

    static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    static let yearFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy"
        return f
    }()
    static let monthFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MM"
        return f
    }()
    static let weekFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private let defaultsKey = "CHOPRootPath"

    init() {
        if let path = UserDefaults.standard.string(forKey: defaultsKey) {
            rootURL = URL(fileURLWithPath: path, isDirectory: true)
        } else {
            let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first
            let fallback = (desktop ?? FileManager.default.homeDirectoryForCurrentUser).appendingPathComponent("CHOP", isDirectory: true)
            rootURL = fallback
            UserDefaults.standard.set(fallback.path, forKey: defaultsKey)
        }
        if let rootURL {
            ensureFolderStructure(at: rootURL)
        }
    }

    // MARK: - Root folder

    func chooseRootFolder() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Choose CHOP Folder"
        if panel.runModal() == .OK, let url = panel.url {
            setRoot(url)
        }
    }

    func setRoot(_ url: URL) {
        rootURL = url
        UserDefaults.standard.set(url.path, forKey: defaultsKey)
        ensureFolderStructure(at: url)
    }

    func ensureFolderStructure(at root: URL) {
        let subfolders = ["Projects", "Logs", "Freewrite", "Archive", "Assets", "Settings"]
        for folder in subfolders {
            let dir = root.appendingPathComponent(folder, isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }

    var isConfigured: Bool { rootURL != nil }

    // MARK: - Date utilities

    /// Returns the Monday (start of week) for a given date
    func mondayOfWeek(_ date: Date = Date()) -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.weekday], from: date)
        let weekday = components.weekday ?? 1
        let daysToMonday = (weekday - 2 + 7) % 7
        return calendar.date(byAdding: .day, value: -daysToMonday, to: date) ?? date
    }

    /// Returns the ISO week year and week number for a given date
    func isoWeek(for date: Date = Date()) -> (year: Int, week: Int) {
        let calendar = Calendar(identifier: .iso8601)
        let components = calendar.dateComponents([.weekOfYear, .yearForWeekOfYear], from: date)
        let year = components.yearForWeekOfYear ?? 0
        let week = components.weekOfYear ?? 0
        return (year, week)
    }

    // MARK: - Projects

    func listProjects() -> [String] {
        guard let rootURL else { return [] }
        let dir = rootURL.appendingPathComponent("Projects", isDirectory: true)
        let items = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey])) ?? []
        return items
            .filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true }
            .map { $0.lastPathComponent }
            .sorted()
    }

    func createProject(_ name: String) {
        guard let rootURL else { return }
        let dir = rootURL.appendingPathComponent("Projects", isDirectory: true).appendingPathComponent(name, isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }

    // MARK: - Paths

    func fileURL(for mode: WritingMode, project: String?, date: Date = Date()) -> URL? {
        guard let rootURL else { return nil }
        let day = Self.dayFormatter.string(from: date)
        switch mode {
        case .project:
            guard let project else { return nil }
            let dir = rootURL.appendingPathComponent("Projects", isDirectory: true).appendingPathComponent(project, isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir.appendingPathComponent("\(day).md")
        case .log:
            let year = Self.yearFormatter.string(from: date)
            let month = Self.monthFormatter.string(from: date)
            let dir = rootURL.appendingPathComponent("Logs", isDirectory: true).appendingPathComponent(year).appendingPathComponent(month)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir.appendingPathComponent("\(day).md")
        case .freewrite:
            let year = Self.yearFormatter.string(from: date)
            let month = Self.monthFormatter.string(from: date)
            let dir = rootURL.appendingPathComponent("Freewrite", isDirectory: true).appendingPathComponent(year).appendingPathComponent(month)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir.appendingPathComponent("\(day).md")
        }
    }

    /// Get the URL for a weekly summary file
    func weeklyFileURL(for mode: WritingMode, project: String?, date: Date = Date()) -> URL? {
        guard let rootURL else { return nil }
        let monday = mondayOfWeek(date)
        let weekStart = Self.dayFormatter.string(from: monday)
        switch mode {
        case .project:
            guard let project else { return nil }
            let dir = rootURL.appendingPathComponent("Projects", isDirectory: true).appendingPathComponent(project, isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir.appendingPathComponent("week-\(weekStart).md")
        case .log:
            let year = Self.yearFormatter.string(from: monday)
            let dir = rootURL.appendingPathComponent("Logs", isDirectory: true).appendingPathComponent(year)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir.appendingPathComponent("week-\(weekStart).md")
        case .freewrite:
            let year = Self.yearFormatter.string(from: monday)
            let dir = rootURL.appendingPathComponent("Freewrite", isDirectory: true).appendingPathComponent(year)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir.appendingPathComponent("week-\(weekStart).md")
        }
    }

    // MARK: - Load / Save

    func loadOrCreate(mode: WritingMode, project: String?, date: Date = Date(), dailyGoal: Int = 1000, focusGoal: Int = 250) -> (URL, String)? {
        guard let url = fileURL(for: mode, project: project, date: date) else { return nil }
        if let data = try? String(contentsOf: url, encoding: .utf8) {
            return (url, data)
        }
        let front = FrontMatter(
            date: Self.dayFormatter.string(from: date),
            mode: mode,
            project: mode == .project ? project : nil,
            dailyGoal: dailyGoal,
            focusGoal: mode == .project ? focusGoal : nil
        )
        let content = front.render()
        try? content.write(to: url, atomically: true, encoding: .utf8)
        return (url, content)
    }

    func save(_ text: String, to url: URL) {
        try? text.write(to: url, atomically: true, encoding: .utf8)
    }

    /// Generate or update a weekly summary that aggregates all daily files for that week
    func generateWeeklySummary(mode: WritingMode, project: String?, date: Date = Date()) -> URL? {
        guard let weeklyURL = weeklyFileURL(for: mode, project: project, date: date) else { return nil }

        let monday = mondayOfWeek(date)
        let (year, week) = isoWeek(for: monday)

        var weeklyContent = "---\n"
        weeklyContent += "date: \(Self.dayFormatter.string(from: monday))\n"
        weeklyContent += "mode: weekly_\(mode.rawValue)\n"
        if let project {
            weeklyContent += "project: \(project)\n"
        }
        weeklyContent += "week: \(week)\n"
        weeklyContent += "year: \(year)\n"
        weeklyContent += "---\n\n"

        let calendar = Calendar.current
        var totalWords = 0

        // Collect all daily files for this week (Mon-Sun)
        for dayOffset in 0..<7 {
            let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: monday)!
            guard let dailyURL = fileURL(for: mode, project: project, date: dayDate) else { continue }

            let dayString = Self.dayFormatter.string(from: dayDate)

            if let dailyContent = try? String(contentsOf: dailyURL, encoding: .utf8) {
                let (_, body) = FrontMatter.parse(dailyContent)
                if !body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    weeklyContent += "## \(dayString)\n\n"
                    weeklyContent += body
                    if !body.hasSuffix("\n") {
                        weeklyContent += "\n"
                    }
                    weeklyContent += "\n"
                    totalWords += WordCounter.count(body)
                }
            }
        }

        weeklyContent += "\n---\n"
        weeklyContent += "**Weekly Total: \(totalWords) words**\n"

        save(weeklyContent, to: weeklyURL)
        return weeklyURL
    }

    // MARK: - Word counts

    func todayCounts(date: Date = Date()) -> (total: Int, focus: Int) {
        guard let rootURL else { return (0, 0) }
        let day = Self.dayFormatter.string(from: date)
        var total = 0
        var focus = 0

        let fm = FileManager.default
        // Projects
        let projectsDir = rootURL.appendingPathComponent("Projects", isDirectory: true)
        if let projectDirs = try? fm.contentsOfDirectory(at: projectsDir, includingPropertiesForKeys: nil) {
            for pdir in projectDirs {
                let file = pdir.appendingPathComponent("\(day).md")
                if let raw = try? String(contentsOf: file, encoding: .utf8) {
                    let (_, body) = FrontMatter.parse(raw)
                    let count = WordCounter.count(body)
                    total += count
                    focus += count
                }
            }
        }
        // Logs
        let year = Self.yearFormatter.string(from: date)
        let month = Self.monthFormatter.string(from: date)
        let logFile = rootURL.appendingPathComponent("Logs/\(year)/\(month)/\(day).md")
        if let raw = try? String(contentsOf: logFile, encoding: .utf8) {
            let (_, body) = FrontMatter.parse(raw)
            total += WordCounter.count(body)
        }
        // Freewrite
        let freeFile = rootURL.appendingPathComponent("Freewrite/\(year)/\(month)/\(day).md")
        if let raw = try? String(contentsOf: freeFile, encoding: .utf8) {
            let (_, body) = FrontMatter.parse(raw)
            total += WordCounter.count(body)
        }
        return (total, focus)
    }

    /// Get all daily files for a specific week
    func weeklyEntries(mode: WritingMode, project: String?, date: Date = Date()) -> [WritingEntry] {
        let monday = mondayOfWeek(date)
        let calendar = Calendar.current
        var entries: [WritingEntry] = []

        for dayOffset in 0..<7 {
            let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: monday)!
            guard let url = fileURL(for: mode, project: project, date: dayDate) else { continue }
            guard FileManager.default.fileExists(atPath: url.path) else { continue }
            guard let raw = try? String(contentsOf: url, encoding: .utf8) else { continue }

            let (front, body) = FrontMatter.parse(raw)
            guard let front else { continue }
            let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
            entries.append(WritingEntry(
                url: url,
                mode: front.mode,
                project: front.project,
                date: front.date,
                wordCount: WordCounter.count(body),
                modified: modified
            ))
        }
        return entries.sorted { $0.date < $1.date }
    }

    /// Check if date has crossed into a new week compared to a previous date
    func hasNewWeek(previousDate: Date, currentDate: Date = Date()) -> Bool {
        let previousMonday = mondayOfWeek(previousDate)
        let currentMonday = mondayOfWeek(currentDate)
        return previousMonday != currentMonday
    }

    // MARK: - Statistics

    /// Calculate daily writing streak (consecutive days with entries)
    func calculateStreak() -> Int {
        var streak = 0
        let calendar = Calendar.current
        var checkDate = Date()

        while true {
            let day = Self.dayFormatter.string(from: checkDate)
            let entries = allEntries().filter { $0.date == day && $0.wordCount > 0 }
            if entries.isEmpty {
                break
            }
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? Date()
        }
        return streak
    }

    /// Get statistics for a specific project
    func projectStats(for projectName: String) -> ProjectStats {
        let entries = allEntries().filter { $0.project == projectName }
        let totalWords = entries.reduce(0) { $0 + $1.wordCount }
        let average = entries.isEmpty ? 0 : totalWords / entries.count
        let lastWritten = entries.max(by: { $0.modified < $1.modified })?.modified
        return ProjectStats(
            id: projectName,
            name: projectName,
            totalWords: totalWords,
            entryCount: entries.count,
            lastWritten: lastWritten,
            averagePerEntry: average
        )
    }

    /// Get statistics for all projects
    func allProjectStats() -> [ProjectStats] {
        let projects = listProjects()
        return projects.map { projectStats(for: $0) }.sorted { $0.totalWords > $1.totalWords }
    }

    /// Calculate weekly statistics for a given week
    func weeklyStats(date: Date = Date()) -> WeeklyStats {
        let monday = mondayOfWeek(date)
        let weekStart = Self.dayFormatter.string(from: monday)
        let calendar = Calendar.current
        var daysWritten = 0
        var totalWords = 0

        for dayOffset in 0..<7 {
            let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: monday)!
            let entries = allEntries().filter { entry in
                Self.dayFormatter.string(from: dayDate) == entry.date && entry.wordCount > 0
            }
            if !entries.isEmpty {
                daysWritten += 1
                totalWords += entries.reduce(0) { $0 + $1.wordCount }
            }
        }

        let average = daysWritten == 0 ? 0 : totalWords / daysWritten
        return WeeklyStats(
            weekStart: weekStart,
            daysWritten: daysWritten,
            totalWords: totalWords,
            averagePerDay: average
        )
    }

    /// Get all weekly stats for the past N weeks
    func recentWeeklyStats(weeks: Int = 12) -> [WeeklyStats] {
        let calendar = Calendar.current
        var stats: [WeeklyStats] = []
        var currentDate = Date()

        for _ in 0..<weeks {
            let stat = weeklyStats(date: currentDate)
            stats.append(stat)
            currentDate = calendar.date(byAdding: .day, value: -7, to: currentDate) ?? currentDate
        }
        return stats.reversed()
    }

    /// Get goal progress for a specific date
    func goalProgress(date: Date = Date()) -> GoalProgress {
        let day = Self.dayFormatter.string(from: date)
        let entries = allEntries().filter { $0.date == day }
        let actual = entries.reduce(0) { $0 + $1.wordCount }
        let dailyGoal = 1000 // Default, could be made configurable
        return GoalProgress(
            date: day,
            target: dailyGoal,
            actual: actual,
            metGoal: actual >= dailyGoal
        )
    }

    /// Get goal progress for the past N days
    func recentGoalProgress(days: Int = 30) -> [GoalProgress] {
        let calendar = Calendar.current
        var progress: [GoalProgress] = []
        var currentDate = Date()

        for _ in 0..<days {
            progress.append(goalProgress(date: currentDate))
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
        }
        return progress.reversed()
    }

    /// Get the last writing session info
    func lastWritingSession() -> WritingSession? {
        guard let lastEntry = allEntries().first else { return nil }
        if let date = Self.dayFormatter.date(from: lastEntry.date) {
            return WritingSession(mode: lastEntry.mode, project: lastEntry.project, date: date)
        }
        return nil
    }

    /// Export entries from a date range as a single markdown file
    func exportDateRange(from startDate: Date, to endDate: Date, mode: WritingMode? = nil) -> String {
        let entries = allEntries().filter { entry in
            guard let entryDate = Self.dayFormatter.date(from: entry.date) else { return false }
            if let mode = mode, entry.mode != mode { return false }
            return entryDate >= startDate && entryDate <= endDate
        }.sorted { $0.date < $1.date }

        var content = "# Writing Export\n"
        content += "**Period:** \(Self.dayFormatter.string(from: startDate)) to \(Self.dayFormatter.string(from: endDate))\n"
        content += "**Total Entries:** \(entries.count)\n"
        content += "**Total Words:** \(entries.reduce(0) { $0 + $1.wordCount })\n\n"

        var currentDate = ""
        for entry in entries {
            if entry.date != currentDate {
                content += "## \(entry.date)\n\n"
                currentDate = entry.date
            }
            if let project = entry.project {
                content += "### [\(entry.mode.title)] \(project)\n"
            } else {
                content += "### \(entry.mode.title)\n"
            }
            content += "**Words:** \(entry.wordCount)\n\n"
        }

        return content
    }

    /// Get entries within a date range
    func entriesBetween(_ startDate: Date, and endDate: Date) -> [WritingEntry] {
        return allEntries().filter { entry in
            guard let entryDate = Self.dayFormatter.date(from: entry.date) else { return false }
            return entryDate >= startDate && entryDate <= endDate
        }
    }

    // MARK: - Archive / Search

    func allEntries() -> [WritingEntry] {
        guard let rootURL else { return [] }
        var entries: [WritingEntry] = []
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: rootURL, includingPropertiesForKeys: [.contentModificationDateKey]) else { return [] }
        for case let url as URL in enumerator {
            guard url.pathExtension == "md" else { continue }
            // Skip weekly summary files in archive view
            let filename = url.lastPathComponent
            guard !filename.hasPrefix("week-") else { continue }
            guard let raw = try? String(contentsOf: url, encoding: .utf8) else { continue }
            let (front, body) = FrontMatter.parse(raw)
            guard let front else { continue }
            let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
            entries.append(WritingEntry(
                url: url,
                mode: front.mode,
                project: front.project,
                date: front.date,
                wordCount: WordCounter.count(body),
                modified: modified
            ))
        }
        return entries.sorted { $0.date > $1.date }
    }
}
