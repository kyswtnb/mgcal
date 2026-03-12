import AppKit
import SwiftUI

class CalendarPanel: NSPanel {
    var isClickThrough: Bool = false {
        didSet {
            self.ignoresMouseEvents = isClickThrough
            self.alphaValue = isClickThrough ? 0.8 : 1.0
        }
    }
    
    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 450, height: 750),
            styleMask: [.borderless, .nonactivatingPanel, .resizable],
            backing: .buffered,
            defer: false
        )
        
        // Floating window always on top
        self.level = .floating
        
        // Appear on all spaces/desktops
        self.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = true
        self.isMovableByWindowBackground = true // Allows dragging without a title bar
        
        // Prevent window from receiving key events but keep it able to respond to mouse events
        self.ignoresMouseEvents = false
    }
    
    // Allows window to receive keyboard events (crucial for login in WKWebView)
    override var canBecomeKey: Bool {
        return true
    }
    
    override var canBecomeMain: Bool {
        return true
    }
}
