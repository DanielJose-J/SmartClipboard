import Foundation

enum ClipboardType: String, Codable {
    case text, url, code
}

struct ClipboardItem: Identifiable, Codable {
    var id = UUID()
    var content: String
    var type: ClipboardType
    var pinned: Bool = false
    var timestamp: Date = Date()
}

