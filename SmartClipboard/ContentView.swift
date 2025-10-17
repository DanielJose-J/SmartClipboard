import SwiftUI

struct ContentView: View {
    @StateObject private var manager = ClipboardManager()
    @State private var searchText = ""
    @State private var selectedFilter: ClipboardType? = nil
    @State private var showCopiedToast = false
    
    var filteredHistory: [ClipboardItem] {
        var items = manager.history
        if let filter = selectedFilter {
            items = items.filter { $0.type == filter }
        }
        if !searchText.isEmpty {
            items = items.filter { $0.content.localizedCaseInsensitiveContains(searchText) }
        }
        return items
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Gradient background
                LinearGradient(gradient: Gradient(colors: [.blue, .purple]),
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                VStack {
                    // Filter buttons
                    Picker("Filter", selection: $selectedFilter) {
                        Text("All").tag(ClipboardType?.none)
                        Text("Text").tag(ClipboardType?.some(.text))
                        Text("Code").tag(ClipboardType?.some(.code))
                        Text("URL").tag(ClipboardType?.some(.url))
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding()
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Clipboard list
                    List {
                        ForEach(filteredHistory) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(item.content)
                                        .lineLimit(1)
                                        .font(.body)
                                        .foregroundColor(.primary)
                                    
                                    Text(item.type.rawValue.capitalized)
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(color(for: item.type))
                                }
                                Spacer()
                                Button(action: { manager.togglePin(item) }) {
                                    Image(systemName: item.pinned ? "pin.fill" : "pin")
                                        .foregroundColor(item.pinned ? .yellow : .white)
                                }
                            }
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 14)
                                            .fill(Color.white.opacity(0.9)))
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                            .onTapGesture {
                                UIPasteboard.general.string = item.content
                                showCopiedToast = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    showCopiedToast = false
                                }
                            }
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { manager.history.remove(at: $0) }
                        }
                    }
                    .listStyle(PlainListStyle())
                    .scrollContentBackground(.hidden)
                }
                
                // Toast message
                if showCopiedToast {
                    VStack {
                        Spacer()
                        Text("✅ Copied to Clipboard")
                            .font(.subheadline)
                            .padding()
                            .background(Color.black.opacity(0.8))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .padding(.bottom, 40)
                    }
                    .transition(.opacity)
                }
            }
            .searchable(text: $searchText)
            .navigationTitle("📋 Smart Clipboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear") { manager.clearAll() }
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    private func color(for type: ClipboardType) -> Color {
        switch type {
        case .text: return .green
        case .url: return .blue
        case .code: return .purple
        }
    }
}

