import SwiftUI

struct LaunchView: View {
    @EnvironmentObject var state: AppState
    @State private var showingProjectPicker = false
    @State private var titleAppeared = false

    var body: some View {
        ZStack {
            LiquidBackground()
            content
        }
        .sheet(isPresented: $showingProjectPicker) {
            ProjectPickerView { project in
                showingProjectPicker = false
                state.startWriting(mode: .project, project: project)
            }
        }
    }

    private var content: some View {
        VStack(spacing: 44) {
            Spacer()

            VStack(spacing: 14) {
                Text("CHOP")
                    .font(.system(size: 96, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.primary, .primary.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                    )
                    .scaleEffect(titleAppeared ? 1 : 0.9)
                    .opacity(titleAppeared ? 1 : 0)
                Text("What are we chopping today?")
                    .font(.system(size: 26, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .opacity(titleAppeared ? 1 : 0)
                    .offset(y: titleAppeared ? 0 : 10)
            }
            .animation(.spring(response: 0.7, dampingFraction: 0.7), value: titleAppeared)
            .onAppear { titleAppeared = true }

            HStack(spacing: 24) {
                ModeCardButton(mode: .project) { showingProjectPicker = true }
                ModeCardButton(mode: .log) { state.startWriting(mode: .log) }
                ModeCardButton(mode: .freewrite) { state.startWriting(mode: .freewrite) }
            }
            .frame(maxWidth: 880)

            Spacer()

            GlassCard {
                VStack(spacing: 8) {
                    Text("Today: \(state.todayTotal) / \(state.dailyGoal) words")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                    Text("Focus: \(state.todayFocus) / \(state.focusGoal) words")
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 48)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { state.refreshTodayCounts() }
    }
}
