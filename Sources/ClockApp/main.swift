import AppKit
import SwiftUI

class ClockWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

struct MainClockContainerView: View {
    @StateObject private var model = ClockDataModel()
    
    var onClose: () -> Void
    var onMinimize: () -> Void
    var onTogglePin: (Bool) -> Void
    
    var body: some View {
        ZStack {
            // Main Clock Canvas
            ClockCanvasView(model: model)
            
            // Hover Overlay Micro Controls
            ControlOverlayView(
                model: model,
                onClose: onClose,
                onMinimize: onMinimize,
                onTogglePin: {
                    model.isAlwaysOnTop.toggle()
                    onTogglePin(model.isAlwaysOnTop)
                }
            )
        }
        .frame(minWidth: 500, minHeight: 160)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var window: ClockWindow?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        
        let initialWidth: CGFloat = 820
        let initialHeight: CGFloat = 240
        
        let screenRect = NSScreen.main?.visibleFrame ?? NSRect(x: 100, y: 100, width: 1000, height: 700)
        let originX = screenRect.midX - initialWidth / 2.0
        let originY = screenRect.midY - initialHeight / 2.0
        
        let windowFrame = NSRect(x: originX, y: originY, width: initialWidth, height: initialHeight)
        
        let window = ClockWindow(
            contentRect: windowFrame,
            styleMask: [.borderless, .resizable],
            backing: .buffered,
            defer: false
        )
        
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.isMovableByWindowBackground = true
        window.minSize = NSSize(width: 480, height: 150)
        
        let containerView = MainClockContainerView(
            onClose: {
                NSApp.terminate(nil)
            },
            onMinimize: { [weak window] in
                window?.miniaturize(nil)
            },
            onTogglePin: { [weak window] isPinned in
                window?.level = isPinned ? .floating : .normal
            }
        )
        
        window.contentView = NSHostingView(rootView: containerView)
        self.window = window
        
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}

// Entry Point
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
