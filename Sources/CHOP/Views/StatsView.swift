import SwiftUI

struct StatsView: View {
    @ObservedObject var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text("Statistics")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                Text("Your writing insights and progress")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color(#colorLiteral(red: 0.2, green: 0.3, blue: 0.5, alpha: 1)), Color(#colorLiteral(red: 0.1, green: 0.2, blue: 0.4, alpha: 1))]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            // Tab selector
            HStack(spacing: 12) {
                ForEach([("Overview", 0), ("Projects", 1), ("History", 2), ("Export", 3)], id: \.1) { label, tag in
                    Button(action: { selectedTab = tag }) {
                        Text(label)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(selectedTab == tag ? .white : .white.opacity(0.6))
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(selectedTab == tag ? Color.white.opacity(0.2) : Color.clear)
                            .cornerRadius(6)
                    }
                }
                Spacer()
            }
            .padding(16)
            .background(Color(#colorLiteral(red: 0.08, green: 0.1, blue: 0.15, alpha: 1)))

            // Content
            ScrollView {
                VStack(spacing: 16) {
                    if selectedTab == 0 {
                        OverviewTab(appState: appState)
                    } else if selectedTab == 1 {
                        ProjectsTab(appState: appState)
                    } else if selectedTab == 2 {
                        HistoryTab(appState: appState)
                    } else if selectedTab == 3 {
                        ExportTab(appState: appState)
                    }
                }
                .padding(24)
            }
            .background(Color(#colorLiteral(red: 0.05, green: 0.07, blue: 0.12, alpha: 1)))

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(#colorLiteral(red: 0.05, green: 0.07, blue: 0.12, alpha: 1)))
    }
}

// MARK: - Overview Tab

struct OverviewTab: View {
    @ObservedObject var appState: AppState

    var body: some View {
        VStack(spacing: 20) {
            // Streak
            StatCard(
                title: "Current Streak",
                value: "\(appState.fileStore.calculateStreak())",
                subtitle: "days",
                icon: "🔥"
            )

            // Today's stats
            let todayProgress = appState.fileStore.goalProgress()
            StatCard(
                title: "Today's Progress",
                value: "\(todayProgress.actual)",
                subtitle: "/ \(todayProgress.target) words",
                progress: Double(todayProgress.actual) / Double(todayProgress.target),
                icon: "✍️"
            )

            // This week
            let weekStats = appState.fileStore.weeklyStats()
            StatCard(
                title: "This Week",
                value: "\(weekStats.totalWords)",
                subtitle: "\(weekStats.daysWritten) days • \(weekStats.averagePerDay) avg/day",
                icon: "📊"
            )

            // Last session
            if let lastSession = appState.fileStore.lastWritingSession() {
                let dateStr = FileStore.dayFormatter.string(from: lastSession.date)
                StatCard(
                    title: "Last Session",
                    value: lastSession.mode.title,
                    subtitle: "\(lastSession.project ?? "General") • \(dateStr)",
                    icon: "⏰"
                )
            }

            // Recent weekly trend
            VStack(alignment: .leading, spacing: 12) {
                Text("Weekly Trend (12 weeks)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)

                let weeklyStats = appState.fileStore.recentWeeklyStats(weeks: 12)
                VStack(spacing: 8) {
                    ForEach(weeklyStats, id: \.weekStart) { week in
                        HStack {
                            Text(week.weekStart)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(width: 80, alignment: .leading)

                            GeometryReader { geo in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(LinearGradient(
                                        gradient: Gradient(colors: [Color(#colorLiteral(red: 0.3, green: 0.6, blue: 0.9, alpha: 1)), Color(#colorLiteral(red: 0.2, green: 0.4, blue: 0.8, alpha: 1))]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ))
                                    .frame(width: max(2, geo.size.width * CGFloat(week.totalWords) / 5000))
                            }
                            .frame(height: 20)

                            Text("\(week.totalWords)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 60, alignment: .trailing)
                        }
                    }
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.05))
            .cornerRadius(10)
        }
    }
}

// MARK: - Projects Tab

struct ProjectsTab: View {
    @ObservedObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Project Statistics")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)

            let projects = appState.fileStore.allProjectStats()
            if projects.isEmpty {
                Text("No projects yet")
                    .foregroundColor(.white.opacity(0.5))
            } else {
                VStack(spacing: 12) {
                    ForEach(projects) { project in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(project.name)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text("\(project.entryCount) entries • \(project.averagePerEntry) avg words")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("\(project.totalWords)")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(Color(#colorLiteral(red: 0.3, green: 0.7, blue: 0.9, alpha: 1)))
                                    if let lastWritten = project.lastWritten {
                                        Text(lastWritten.formatted(date: .abbreviated, time: .omitted))
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                }
                            }
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(8)
                    }
                }
            }
        }
    }
}

// MARK: - History Tab

struct HistoryTab: View {
    @ObservedObject var appState: AppState
    @State private var daysToShow = 30

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Goal Progress (30 days)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)

            let progress = appState.fileStore.recentGoalProgress(days: daysToShow)
            VStack(spacing: 8) {
                ForEach(progress, id: \.date) { day in
                    HStack {
                        Text(day.date)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                            .frame(width: 80, alignment: .leading)

                        GeometryReader { geo in
                            HStack(spacing: 2) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(day.metGoal ? Color(#colorLiteral(red: 0.3, green: 0.8, blue: 0.5, alpha: 1)) : Color(#colorLiteral(red: 0.8, green: 0.3, blue: 0.3, alpha: 1)))
                                    .frame(width: max(2, geo.size.width * CGFloat(day.actual) / CGFloat(day.target)))
                                Spacer()
                            }
                        }
                        .frame(height: 16)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(4)

                        Text("\(day.actual)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 50, alignment: .trailing)
                    }
                }
            }
        }
    }
}

// MARK: - Export Tab

struct ExportTab: View {
    @ObservedObject var appState: AppState
    @State private var startDate = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
    @State private var endDate = Date()
    @State private var exportedContent = ""
    @State private var showExportSuccess = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Export Writing")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)

            VStack(alignment: .leading, spacing: 12) {
                Text("Date Range")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("From")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        DatePicker("", selection: $startDate, displayedComponents: .date)
                            .labelsHidden()
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("To")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        DatePicker("", selection: $endDate, displayedComponents: .date)
                            .labelsHidden()
                    }
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.05))
            .cornerRadius(8)

            let entries = appState.fileStore.entriesBetween(startDate, and: endDate)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Selected: \(entries.count) entries")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text("\(entries.reduce(0) { $0 + $1.wordCount }) words")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(#colorLiteral(red: 0.3, green: 0.7, blue: 0.9, alpha: 1)))
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.05))
            .cornerRadius(8)

            Button(action: {
                let export = appState.fileStore.exportDateRange(from: startDate, to: endDate)
                exportedContent = export
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(export, forType: .string)
                showExportSuccess = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    showExportSuccess = false
                }
            }) {
                HStack {
                    Image(systemName: "arrow.down.doc")
                    Text("Copy Export to Clipboard")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color(#colorLiteral(red: 0.3, green: 0.6, blue: 0.9, alpha: 1)))
                .cornerRadius(8)
            }

            if showExportSuccess {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Copied to clipboard!")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                }
                .padding(12)
                .background(Color.green.opacity(0.2))
                .cornerRadius(8)
                .transition(.opacity)
            }
        }
    }
}

// MARK: - Helpers

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    var progress: Double? = nil
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    Text(value)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                Spacer()
                Text(icon)
                    .font(.system(size: 28))
            }

            Text(subtitle)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.6))

            if let progress = progress {
                GeometryReader { geo in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [Color(#colorLiteral(red: 0.3, green: 0.6, blue: 0.9, alpha: 1)), Color(#colorLiteral(red: 0.2, green: 0.4, blue: 0.8, alpha: 1))]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .frame(width: geo.size.width * progress)
                            , alignment: .leading
                        )
                }
                .frame(height: 6)
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .cornerRadius(10)
    }
}

#Preview {
    StatsView(appState: AppState())
}
