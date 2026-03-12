import AppKit
import SwiftUI

class MgcalDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var calendarPanel: CalendarPanel!
    var settingsWindow: NSWindow?
    
    func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool {
        return false
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Setup NSPanel
        calendarPanel = CalendarPanel()
        
        // Read opacity setting
        let storedOpacity = UserDefaults.standard.double(forKey: "windowOpacity")
        if storedOpacity > 0 {
            calendarPanel.alphaValue = storedOpacity
        }
        
        // Read click-through setting
        let storedClickThrough = UserDefaults.standard.bool(forKey: "isClickThrough")
        calendarPanel.isClickThrough = storedClickThrough
        
        let contentView = CalendarContentView()
        let hostingView = NSHostingView(rootView: contentView)
        calendarPanel.contentView = hostingView
        
        calendarPanel.makeKeyAndOrderFront(nil)
        
        // Determine screen placement (e.g., top right) if we want to default somewhere
        if let screen = NSScreen.main {
            let rect = screen.visibleFrame
            let x = rect.maxX - calendarPanel.frame.width - 20
            let y = rect.maxY - calendarPanel.frame.height - 20
            calendarPanel.setFrameOrigin(NSPoint(x: x, y: y))
        }
        
        // Setup Menu Bar Item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "calendar", accessibilityDescription: "mgcal")
        }
        
        setupMenu()
    }
    
    func setupMenu() {
        let menu = NSMenu()
        
        let toggleVisibilityItem = NSMenuItem(title: "Hide Calendar", action: #selector(toggleVisibility(_:)), keyEquivalent: "h")
        toggleVisibilityItem.target = self
        menu.addItem(toggleVisibilityItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let preferencesItem = NSMenuItem(title: "Preferences...", action: #selector(openPreferences(_:)), keyEquivalent: ",")
        preferencesItem.target = self
        menu.addItem(preferencesItem)
        
        let clickThroughItem = NSMenuItem(title: "Enable Click-through", action: #selector(toggleClickThrough(_:)), keyEquivalent: "c")
        clickThroughItem.target = self
        // Update title based on initial state
        if calendarPanel.isClickThrough {
            clickThroughItem.title = "Disable Click-through"
        }
        menu.addItem(clickThroughItem)
        
        menu.addItem(NSMenuItem.separator())
        
        menu.addItem(NSMenuItem(title: "Quit mgcal", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        
        statusItem.menu = menu
    }
    
    @objc func toggleVisibility(_ sender: NSMenuItem) {
        if calendarPanel.isVisible {
            calendarPanel.orderOut(nil)
            sender.title = "Show Calendar"
        } else {
            calendarPanel.makeKeyAndOrderFront(nil)
            sender.title = "Hide Calendar"
        }
    }
    
    @objc func toggleClickThrough(_ sender: NSMenuItem) {
        let newState = !calendarPanel.isClickThrough
        calendarPanel.isClickThrough = newState
        UserDefaults.standard.set(newState, forKey: "isClickThrough")
        
        if newState {
            sender.title = "Disable Click-through"
        } else {
            sender.title = "Enable Click-through"
        }
    }
    
    @objc func openPreferences(_ sender: NSMenuItem) {
        if settingsWindow == nil {
            let hostingController = NSHostingController(rootView: SettingsView(calendarPanel: calendarPanel))
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 350, height: 300),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = "mgcal Preferences"
            window.contentViewController = hostingController
            window.center()
            window.isReleasedWhenClosed = false
            settingsWindow = window
        }
        
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }
}
