import Foundation
import SwiftUI

class ClipboardManager: ObservableObject {
    @Published var history: [ClipboardItem] = []
    private var timer: Timer?
    
    init() {
        loadHistory()
        startMonitoring()
    }
    
    func startMonitoring() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            self.checkClipboard()
        }
    }
    
    func checkClipboard() {
        if let text = UIPasteboard.general.string {
            if history.first?.content != text {
                let type = categorize(text: text)
                let item = ClipboardItem(content: text, type: type)
                history.insert(item, at: 0)
                saveHistory()
            }
        }
    }
    
    private func categorize(text: String) -> ClipboardType {
        if text.lowercased().hasPrefix("http") { return .url }
        if text.contains("{") || text.contains("func") || text.contains("=") {
            return .code
        }
        return .text
    }
    
    func togglePin(_ item: ClipboardItem) {
        if let index = history.firstIndex(where: { $0.id == item.id }) {
            history[index].pinned.toggle()
            saveHistory()
        }
    }
    
    func delete(_ item: ClipboardItem) {
        history.removeAll { $0.id == item.id }
        saveHistory()
    }
    
    func clearAll() {
        history.removeAll()
        saveHistory()
    }
    
    private func saveHistory() {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: "clipboardHistory")
        }
    }
    
    private func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: "clipboardHistory"),
           let saved = try? JSONDecoder().decode([ClipboardItem].self, from: data) {
            self.history = saved
        }
    }
}

