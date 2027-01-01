import Foundation

/// What the app did and where it stopped, for finding faults. `file` never contains what the user said; `words` does, and is only written if the user asks.
enum Log {
    static let file = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/Parayu.log")
    static let words = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/Parayu-words.log")
    private static let q = DispatchQueue(label: "parayu.log")

    static func write(_ s: String, to file: URL = Log.file) {
        let line = Data("\(Date().formatted(.iso8601)) \(s)\n".utf8)
        q.async {
            if let h = try? FileHandle(forWritingTo: file) {
                if ((try? h.seekToEnd()) ?? 0) > 200_000 { try? h.truncate(atOffset: 0) }
                try? h.write(contentsOf: line)
                try? h.close()
            } else { try? line.write(to: file) }
        }
    }
}
