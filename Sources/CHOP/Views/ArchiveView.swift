import SwiftUI

struct ArchiveView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ZStack(alignment: .topLeading) {
            LiquidBackground().opacity(0.4)

            VStack(alignment: .leading, spacing: 20) {
                Text("Archive").font(.system(size: 44, weight: .heavy, design: .rounded))

                let entries = state.fileStore.allEntries()
                if entries.isEmpty {
                    Text("Nothing written yet.")
                        .font(.system(size: 18, design: .rounded))
                        .foregroundStyle(.secondary)
                } else {
                    List(entries) { entry in
                        Button {
                            open(entry)
                        } label: {
                            HStack {
                                Label(entry.date, systemImage: entry.mode.icon)
                                if let project = entry.project {
                                    Text(project).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(entry.wordCount) words")
                                    .foregroundStyle(.secondary)
                                    .font(.system(size: 15, design: .rounded))
                            }
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .padding(28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func open(_ entry: WritingEntry) {
        state.saveCurrentFile()
        state.currentMode = entry.mode
        state.currentProject = entry.project
        state.currentFileURL = entry.url
        if let raw = try? String(contentsOf: entry.url, encoding: .utf8) {
            let (_, body) = FrontMatter.parse(raw)
            state.currentText = body
        }
        state.screen = .editor
    }
}
