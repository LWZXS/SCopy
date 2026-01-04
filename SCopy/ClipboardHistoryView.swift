//
//  ClipboardHistoryView.swift
//  SCopy
//
//  Created by LinWeiZhao on 2025/3/30.
//

import SwiftUI

struct ClipboardHistoryView: View {
    @ObservedObject private var clipboard = ClipboardManager.shared
    @State private var scrollProxy: ScrollViewProxy?
    
    var body: some View {
        VStack {
            // 标题和清空按钮
            HStack {
                Text("剪贴板历史")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    clipboard.clearHistory()
                }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding([.top, .horizontal])
            
            Divider()
            
            if clipboard.clipboardItems.isEmpty {
                Text("剪贴板历史为空")
                    .foregroundColor(.secondary)
                    .frame(maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    List {
                        ForEach(clipboard.clipboardItems) { item in
                            HStack {
                                // 内容区域
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.textContent)
                                        .lineLimit(3)
                                        .font(.system(size: 12))
                                    
                                    Text(item.date, style: .time)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    item.textContent == clipboard.currentContent
                                    ? Color.blue.opacity(0.2)
                                    : Color(nsColor: .controlBackgroundColor)
                                )
                                .cornerRadius(4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(
                                            item.textContent == clipboard.currentContent
                                            ? Color.blue
                                            : Color.gray.opacity(0.2),
                                            lineWidth: 1
                                        )
                                )
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    clipboard.copyToClipboard(item)
                                }
                                
                                // 收藏按钮
                                Button(action: {
                                    clipboard.toggleStar(for: item.id) // 这里改为传递id
                                }) {
                                    Image(systemName: item.isStarred ? "star.fill" : "star")
                                        .foregroundColor(item.isStarred ? .yellow : .gray)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .help(item.isStarred ? "取消收藏" : "收藏")
                            }
                            .id(item.id)
                            .contextMenu {
                                Button("删除") {
                                    clipboard.removeItem(item)
                                }
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                    .onAppear {
                        self.scrollProxy = proxy
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            scrollToBottom(animated: false)
                        }
                    }
                    .onChange(of: clipboard.clipboardItems.count) { _ in
                        scrollToBottom(animated: true)
                    }
                }
                .frame(width: 300, height: 350)
            }
        }
    }
    
    private func scrollToBottom(animated: Bool) {
        guard let lastItem = clipboard.clipboardItems.last else { return }
        
        if animated {
            withAnimation {
                scrollProxy?.scrollTo(lastItem.id, anchor: .bottom)
            }
        } else {
            scrollProxy?.scrollTo(lastItem.id, anchor: .bottom)
        }
        
        // 二次确认滚动位置
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            scrollProxy?.scrollTo(lastItem.id, anchor: .bottom)
        }
    }
}
