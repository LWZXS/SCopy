//
//  ClipboardManager.swift
//  SCopy
//
//  Created by LinWeiZhao on 2025/3/30.
//

import AppKit

class ClipboardManager: ObservableObject {
    static let shared = ClipboardManager()
    private let pasteboard = NSPasteboard.general
    private var changeCount: Int
    private var timer: Timer?
    private let userDefaults = UserDefaults.standard
    private let starredItemsKey = "starredClipboardItems"
    
    @Published var clipboardItems: [ClipboardItem] = [] {
        didSet {
            saveStarredItems()
        }
    }
    @Published var currentContent: String = ""  // 添加当前内容跟踪
    
    init() {
        changeCount = pasteboard.changeCount
        currentContent = pasteboard.string(forType: .string) ?? ""
        loadStarredItems()
        startMonitoring()
    }
    
    // 加载收藏的条目
    private func loadStarredItems() {
        if let data = userDefaults.data(forKey: starredItemsKey),
           let items = try? JSONDecoder().decode([ClipboardItem].self, from: data) {
            clipboardItems = items
        }
    }
    
    // 保存收藏的条目
    private func saveStarredItems() {
        let starredItems = clipboardItems.filter { $0.isStarred }
        if let data = try? JSONEncoder().encode(starredItems) {
            userDefaults.set(data, forKey: starredItemsKey)
        }
    }
    
    deinit {
        timer?.invalidate()
    }
    
    private func startMonitoring() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkForNewItems()
        }
    }
    
    private func checkForNewItems() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            
            let currentChangeCount = self.pasteboard.changeCount
            guard currentChangeCount != self.changeCount else { return }
            
            self.changeCount = currentChangeCount
            
            guard let string = self.pasteboard.string(forType: .string), !string.isEmpty else { return }
            
            DispatchQueue.main.async {
                self.currentContent = string  // 更新当前内容
                
                // 检查是否已存在相同内容
                if let existingIndex = self.clipboardItems.firstIndex(where: { $0.textContent == string }) {
                    // 如果已存在，替换整个条目以更新日期
                    let existingItem = self.clipboardItems[existingIndex]
                    let updatedItem = ClipboardItem(
                        id: existingItem.id,
                        content: existingItem.content,
                        date: Date(),  // 更新日期
                        isStarred: existingItem.isStarred
                    )
                    self.clipboardItems[existingIndex] = updatedItem
                } else {
                    // 如果不存在，创建新条目（默认未收藏）
                    let newItem = ClipboardItem(content: .text(string), date: Date(), isStarred: false)
                    self.clipboardItems.append(newItem)
                    
                    // 限制总数，但保留收藏项
                    if self.clipboardItems.count > 20 {
                        if let firstUnstarred = self.clipboardItems.firstIndex(where: { !$0.isStarred }) {
                            self.clipboardItems.remove(at: firstUnstarred)
                        }
                    }
                }
                
                // 确保列表按日期排序（最新在最下）
                self.clipboardItems.sort { $0.date < $1.date }
            }
        }
    }
    
    func toggleStar(for itemId: UUID) {
        if let index = clipboardItems.firstIndex(where: { $0.id == itemId }) {
            var updatedItem = clipboardItems[index]
            updatedItem.isStarred.toggle()
            clipboardItems[index] = updatedItem
            saveStarredItems()
        }
    }
    
    func copyToClipboard(_ item: ClipboardItem) {
        DispatchQueue.main.async {
            self.pasteboard.clearContents()
            self.pasteboard.setString(item.textContent, forType: .string)
            self.currentContent = item.textContent
        }
    }
    
    func removeItem(_ item: ClipboardItem) {
        DispatchQueue.main.async {
            self.clipboardItems.removeAll { $0.id == item.id }
        }
    }
    
    func clearHistory() {
        DispatchQueue.main.async {
            self.clipboardItems.removeAll()
        }
    }
}

struct ClipboardItem: Identifiable, Equatable, Codable {
    let id: UUID
    let content: ClipboardContent
    var date: Date  // 改为 var 以便修改
    var isStarred: Bool
    
    // 提供默认初始化值
    init(id: UUID = UUID(),
         content: ClipboardContent,
         date: Date = Date(),
         isStarred: Bool = false) {
        self.id = id
        self.content = content
        self.date = date
        self.isStarred = isStarred
    }
    
    var textContent: String {
        switch content {
        case .text(let text): return text
        }
    }
}

enum ClipboardContent: Equatable, Codable {
    case text(String)
}
