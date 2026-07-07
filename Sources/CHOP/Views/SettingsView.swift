import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ZStack {
            LiquidBackground().opacity(0.4)

            Form {
                Section("CHOP Folder") {
                    HStack {
                        Text(state.fileStore.rootURL?.path ?? "Not set")
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.head)
                        Spacer()
                        Button("Choose…") {
                            state.fileStore.chooseRootFolder()
                        }
                        if let root = state.fileStore.rootURL {
                            Button("Open in Finder") {
                                NSWorkspace.shared.open(root)
                            }
                        }
                    }
                }

                Section("Daily Goals") {
                    Stepper("Daily words: \(state.dailyGoal)", value: $state.dailyGoal, in: 100...10000, step: 50)
                    Stepper("Focus words: \(state.focusGoal)", value: $state.focusGoal, in: 50...5000, step: 25)
                }

                Section {
                    Text("Chop away. One piece at a time.")
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            .font(.system(size: 17, design: .rounded))
            .scrollContentBackground(.hidden)
            .padding(24)
            .frame(minWidth: 460)
        }
    }
}
