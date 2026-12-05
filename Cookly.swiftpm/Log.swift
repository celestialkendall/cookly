import Foundation

/// Prints important events to the Swift Playgrounds console.
/// Every line starts with a time so you can follow what happened.
enum Log {
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    private static var time: String { formatter.string(from: Date()) }

    static func info(_ message: String) {
        print("🍳 [\(time)] \(message)")
    }

    static func warn(_ message: String) {
        print("⚠️ [\(time)] \(message)")
    }
}
