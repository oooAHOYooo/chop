import SwiftUI

struct SearchView: View {
    @EnvironmentObject var state: AppState
    @State private var query = ""

    private var results: [(entry: WritingEntry, snippet: String)] {
        guard !query.isEmpty else { return [] }
        let all = state.fileStore.allEntries()
        var matches: [(WritingEntry, String)] = []
        for entry in all {
            guard let raw = try? String(contentsOf: entry.url, encoding: .utf8) else { continue }
            let (_, body) = FrontMatter.parse(raw)
            if let range = body.range(of: query, options: .caseInsensitive) {
                let start = body.index(range.lowerBound, offsetBy: -30, limitedBy: body.startIndex) ?? body.startIndex
                let end = body.index(range.upperBound, offsetBy: 30, limitedBy: body.endIndex) ?? body.endIndex
                matches.append((entry, "…" + body[start..<end] + "…"))
            }
        }
        return matches
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            LiquidBackground().opacity(0.4)

            VStack(alignment: .leading, spacing: 20) {
                Text("Search").font(.system(size: 44, weight: .heavy, design: .rounded))

                TextField("Search all writing…", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 18, design: .rounded))
                    .frame(maxWidth: 440)

                if query.isEmpty {
                    Text("Type to search across every entry.")
                        .font(.system(size: 18, design: .rounded))
                        .foregroundStyle(.secondary)
                } else if results.isEmpty {
                    Text("No matches.")
                        .font(.system(size: 18, design: .rounded))
                        .foregroundStyle(.secondary)
                } else {
                    List(results, id: \.entry.id) { result in
                        Button {
                            open(result.entry)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Label(result.entry.date, systemImage: result.entry.mode.icon)
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                Text(result.snippet)
                                    .font(.system(size: 15, design: .rounded))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .scrollContentBackground(.hidden)
                }
                Spacer()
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
