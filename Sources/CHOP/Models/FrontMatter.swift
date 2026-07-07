import Foundation

struct FrontMatter {
    var date: String
    var mode: WritingMode
    var project: String?
    var dailyGoal: Int
    var focusGoal: Int?

    func render() -> String {
        var lines = [
            "---",
            "date: \(date)",
            "mode: \(mode.rawValue)"
        ]
        if let project {
            lines.append("project: \(project)")
        }
        lines.append("daily_goal: \(dailyGoal)")
        if let focusGoal {
            lines.append("focus_goal: \(focusGoal)")
        }
        lines.append("---")
        lines.append("")
        return lines.joined(separator: "\n")
    }

    /// Splits a raw markdown file into (frontmatter fields, body text).
    static func parse(_ raw: String) -> (FrontMatter?, String) {
        guard raw.hasPrefix("---") else { return (nil, raw) }
        let lines = raw.components(separatedBy: "\n")
        guard lines.first == "---" else { return (nil, raw) }
        var fields: [String: String] = [:]
        var i = 1
        while i < lines.count, lines[i] != "---" {
            let parts = lines[i].split(separator: ":", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            if parts.count == 2 {
                fields[parts[0]] = parts[1]
            }
            i += 1
        }
        let bodyStart = min(i + 1, lines.count)
        let body = lines[bodyStart...].joined(separator: "\n")

        guard let dateStr = fields["date"],
              let modeStr = fields["mode"],
              let mode = WritingMode(rawValue: modeStr) else {
            return (nil, raw)
        }
        let front = FrontMatter(
            date: dateStr,
            mode: mode,
            project: fields["project"],
            dailyGoal: Int(fields["daily_goal"] ?? "") ?? 1000,
            focusGoal: Int(fields["focus_goal"] ?? "")
        )
        return (front, body.trimmingCharacters(in: .init(charactersIn: "\n")) + "\n")
    }
}
