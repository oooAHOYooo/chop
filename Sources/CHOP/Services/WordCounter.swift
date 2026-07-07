import Foundation

enum WordCounter {
    static func count(_ text: String) -> Int {
        text.split { $0.isWhitespace || $0.isNewline }
            .filter { !$0.isEmpty }
            .count
    }
}
