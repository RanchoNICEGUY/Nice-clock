import SwiftUI

struct ControlOverlayView: View {
    @ObservedObject var model: ClockDataModel
    var onClose: () -> Void
    var onMinimize: () -> Void
    var onTogglePin: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var isHovered = false
    @State private var showSettings = false
    @State private var visible = false
    @FocusState private var focused: Control?

    private enum Control { case pin, theme, settings, minimize, close }

    private var showControls: Bool { visible || showSettings || focused != nil || voiceOver }
    private var ink: Color { model.currentTheme == .minimal ? .black : .white }

    var body: some View {
        VStack {
            HStack(spacing: 6) {
                Image(systemName: "hand.tap")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(ink.opacity(0.5))
                    .padding(.leading, 6)
                    .accessibilityHidden(true)
                Spacer()
                control(.pin, model.isAlwaysOnTop ? "pin.fill" : "pin",
                        model.isAlwaysOnTop ? "取消置顶" : "窗口置顶", action: onTogglePin)
                control(.theme, "paintpalette", "切换主题，当前为\(model.currentTheme.rawValue)") {
                    let themes = ClockTheme.allCases
                    if let current = themes.firstIndex(of: model.currentTheme) {
                        model.currentTheme = themes[(current + 1) % themes.count]
                    }
                }
                control(.settings, "gearshape", "时钟设置") { showSettings.toggle() }
                    .popover(isPresented: $showSettings, arrowEdge: .top) { settings }
                control(.minimize, "minus", "最小化", action: onMinimize)
                control(.close, "xmark", "关闭时钟", action: onClose)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(ink.opacity(0.08)))
            .opacity(showControls ? 1 : 0)
            .allowsHitTesting(showControls)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: showControls)
            .padding(8)
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .onHover { hover in
            isHovered = hover
            if hover { visible = true }
        }
        .task(id: isHovered || showSettings) {
            guard !isHovered, !showSettings else { return }
            do {
                try await Task.sleep(nanoseconds: 1_000_000_000)
                visible = false
            } catch { /* 鼠标返回或弹层打开时取消延时隐藏。 */ }
        }
    }

    private func control(_ kind: Control, _ symbol: String, _ label: String,
                         action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(kind == .close ? .red : ink.opacity(0.85))
                .frame(width: 26, height: 26)
                .background(Circle().fill(ink.opacity(0.1)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .focused($focused, equals: kind)
        .accessibilityLabel(label)
        .help(label)
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("时钟设置").font(.headline)
            Toggle("24 小时制", isOn: $model.is24HourFormat).toggleStyle(.switch)
            if reduceMotion {
                Text("已跟随系统的“减弱动态效果”设置，指针直接切换到新时间。")
                    .font(.callout).foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("过渡时长  \(String(format: "%.2f", model.transitionDuration)) 秒")
                        .monospacedDigit()
                    Slider(value: $model.transitionDuration, in: 0.2...1.2, step: 0.05)
                        .accessibilityLabel("过渡时长")
                        .accessibilityValue("\(String(format: "%.2f", model.transitionDuration)) 秒")
                }
            }
            Picker("主题", selection: $model.currentTheme) {
                ForEach(ClockTheme.allCases) { theme in Text(theme.rawValue).tag(theme) }
            }
            .pickerStyle(.menu)
        }
        .padding(16)
        .frame(width: 270)
    }
}
