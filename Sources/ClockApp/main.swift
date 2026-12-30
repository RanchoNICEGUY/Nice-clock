import AppKit
import SwiftUI

class ClockWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

struct MainClockContainerView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
        .onAppear {
            model.reduceMotion = reduceMotion
            model.startClockTimer()
        }
        .onChange(of: reduceMotion) { enabled in model.reduceMotion = enabled }
        .onDisappear { model.stopClockTimer() }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didMiniaturizeNotification)) { note in
            if note.object is ClockWindow { model.stopClockTimer() }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didDeminiaturizeNotification)) { note in
            if note.object is ClockWindow { model.startClockTimer() }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var window: ClockWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)

        let initialWidth = ClockLayout.initialSize.width
        let initialHeight = ClockLayout.initialSize.height

        let screenRect = NSScreen.main?.visibleFrame ?? NSRect(x: 100, y: 100, width: 1000, height: 700)
        let originX = screenRect.midX - initialWidth / 2.0
        let originY = screenRect.midY - initialHeight / 2.0

        let windowFrame = NSRect(x: originX, y: originY, width: initialWidth, height: initialHeight)

        let window = ClockWindow(
            contentRect: windowFrame,
            styleMask: [.borderless, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )

        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.isMovableByWindowBackground = true
        window.minSize = NSSize(width: 500, height: 160)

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

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if let window, window.isMiniaturized {
            window.deminiaturize(nil)
            window.makeKeyAndOrderFront(nil)
            return false
        }
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}

// 在创建 NSApplication 之前处理命令行，预览和帮助不会打开窗口。
switch ClockCommand(arguments: Array(CommandLine.arguments.dropFirst())) {
case .app:
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
case .help:
    print(ClockCommand.usage)
case .preview(let readout):
    print(ClockPreview.svg(for: readout))
case .invalid:
    FileHandle.standardError.write(Data((ClockCommand.usage + "\n").utf8))
    exit(64)
}
