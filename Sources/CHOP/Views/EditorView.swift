import SwiftUI

struct EditorView: View {
    @EnvironmentObject var state: AppState
    @FocusState private var editorFocused: Bool

    @State private var typewriterMode = false
    @State private var focusMode = false

    private var wordCount: Int { WordCounter.count(state.currentText) }

    var body: some View {
        ZStack {
            LiquidBackground().opacity(0.5)

            VStack(spacing: 0) {
                if !focusMode {
                    header
                }

                TextEditor(text: Binding(
                    get: { state.currentText },
                    set: { state.currentText = $0; state.textDidChange() }
                ))
                .focused($editorFocused)
                .font(.system(size: focusMode ? 26 : 22, weight: .regular, design: .serif))
                .lineSpacing(10)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, focusMode ? 160 : 60)
                .padding(.top, typewriterMode ? 220 : 32)
                .padding(.bottom, typewriterMode ? 320 : 32)
                .background(.clear)

                if !focusMode {
                    footer
                }
            }
        }
        .toolbar {
            ToolbarItemGroup {
                Toggle(isOn: $typewriterMode.animation(.spring(response: 0.4, dampingFraction: 0.75))) {
                    Image(systemName: "text.alignvertical.center")
                }
                .help("Typewriter mode")

                Toggle(isOn: $focusMode.animation(.spring(response: 0.4, dampingFraction: 0.75))) {
                    Image(systemName: "eye.slash")
                }
                .help("Focus mode")

                Button {
                    toggleFullscreen()
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                }
                .help("Fullscreen")
            }
        }
        .onAppear {
            state.refreshTodayCounts()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                editorFocused = true
            }
        }
        .onChange(of: state.currentFileURL) { _ in
            editorFocused = true
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            Label(modeLabel, systemImage: state.currentMode.icon)
                .font(.system(size: 22, weight: .bold, design: .rounded))

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("Today: \(state.todayTotal) / \(state.dailyGoal)")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                Text("Focus: \(state.todayFocus) / \(state.focusGoal)")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial)
    }

    private var modeLabel: String {
        if state.currentMode == .project, let project = state.currentProject {
            return "Project — \(project)"
        }
        return state.currentMode.title
    }

    private var footer: some View {
        HStack {
            Text(state.currentFileURL?.path ?? "")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.tertiary)
                .lineLimit(1)
                .truncationMode(.head)

            Spacer()

            if let lastSaved = state.lastSaved {
                Text("Saved \(lastSaved.formatted(date: .omitted, time: .shortened))")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.tertiary)
            }

            Text("\(wordCount) words")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }

    private func toggleFullscreen() {
        NSApp.keyWindow?.toggleFullScreen(nil)
    }
}
