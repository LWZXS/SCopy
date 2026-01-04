//
//  StatusBarController.swift
//  SCopy
//
//  Created by LinWeiZhao on 2025/3/30.
//

import SwiftUI

class StatusBarController {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    
    init() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
            self.popover = NSPopover()
            
            self.setupPopover()
            self.setupStatusButton()
        }
    }
    
    private func setupPopover() {
        popover?.contentSize = NSSize(width: 300, height: 400)
        popover?.behavior = .transient
        popover?.contentViewController = NSHostingController(rootView: ClipboardHistoryView())
    }
    
    private func setupStatusButton() {
        guard let button = statusItem?.button else { return }
        
        button.image = NSImage(systemSymbolName: "clipboard", accessibilityDescription: "Clipboard History")
        button.action = #selector(togglePopover)
        button.target = self
    }
    
    @objc private func togglePopover() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self,
                  let popover = self.popover,
                  let button = self.statusItem?.button else {
                return
            }
            
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }
}
