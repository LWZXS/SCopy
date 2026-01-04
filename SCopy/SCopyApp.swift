//
//  SCopyApp.swift
//  SCopy
//
//  Created by LinWeiZhao on 2025/3/30.
//

import SwiftUI

@main
struct SCopyApp: App {
    @StateObject private var clipboard = ClipboardManager.shared
    
    private let statusBar = StatusBarController()
    init() {
        DispatchQueue.main.async {
            NSApp?.setActivationPolicy(.accessory)
        }
    }
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

