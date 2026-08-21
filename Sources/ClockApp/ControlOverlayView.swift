import SwiftUI

public struct ControlOverlayView: View {
    @ObservedObject public var model: ClockDataModel
    public var onClose: () -> Void
    public var onMinimize: () -> Void
    public var onTogglePin: () -> Void
    
    @State private var isHovered: Bool = false
    @State private var showSettings: Bool = false
    @State private var opacity: Double = 0.0
    @State private var hideTimer: Timer?
    
    public init(
        model: ClockDataModel,
        onClose: @escaping () -> Void,
        onMinimize: @escaping () -> Void,
        onTogglePin: @escaping () -> Void
    ) {
        self.model = model
        self.onClose = onClose
        self.onMinimize = onMinimize
        self.onTogglePin = onTogglePin
    }
    
    public var body: some View {
        VStack {
            HStack(spacing: 8) {
                // Drag handle icon / hint
                Image(systemName: "hand.tap")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(model.currentTheme == .minimal ? .black.opacity(0.4) : .white.opacity(0.4))
                    .padding(.leading, 6)
                
                Spacer()
                
                // Pin / Always on Top Button
                Button(action: {
                    onTogglePin()
                    resetHideTimer()
                }) {
                    Image(systemName: model.isAlwaysOnTop ? "pin.fill" : "pin")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(model.isAlwaysOnTop ? Color.yellow : (model.currentTheme == .minimal ? .black.opacity(0.6) : .white.opacity(0.7)))
                        .frame(width: 22, height: 22)
                        .background(buttonBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(PlainButtonStyle())
                .help(model.isAlwaysOnTop ? "取消置顶" : "窗口置顶")
                
                // Theme Switcher Button
                Button(action: {
                    cycleTheme()
                    resetHideTimer()
                }) {
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(model.currentTheme == .minimal ? .black.opacity(0.6) : .white.opacity(0.7))
                        .frame(width: 22, height: 22)
                        .background(buttonBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(PlainButtonStyle())
                .help("切换主题 (\(model.currentTheme.rawValue))")
                
                // Settings Popover Button
                Button(action: {
                    showSettings.toggle()
                    resetHideTimer()
                }) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(model.currentTheme == .minimal ? .black.opacity(0.6) : .white.opacity(0.7))
                        .frame(width: 22, height: 22)
                        .background(buttonBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(PlainButtonStyle())
                .popover(isPresented: $showSettings, arrowEdge: .top) {
                    settingsPopoverView
                }
                .help("设置")
                
                // Minimize Button
                Button(action: {
                    onMinimize()
                }) {
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(model.currentTheme == .minimal ? .black.opacity(0.6) : .white.opacity(0.7))
                        .frame(width: 22, height: 22)
                        .background(buttonBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(PlainButtonStyle())
                .help("最小化")
                
                // Close Button
                Button(action: {
                    onClose()
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color.red.opacity(0.9))
                        .frame(width: 22, height: 22)
                        .background(buttonBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(PlainButtonStyle())
                .help("关闭")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(model.currentTheme == .minimal ? Color.black.opacity(0.08) : Color.white.opacity(0.12))
                    .blur(radius: 0.5)
            )
            .opacity(opacity)
            .animation(.easeInOut(duration: 0.25), value: opacity)
            .padding(.top, 10)
            .padding(.trailing, 10)
            
            Spacer()
        }
        .onHover { hover in
            isHovered = hover
            if hover {
                opacity = 1.0
                resetHideTimer()
            } else if !showSettings {
                scheduleHideTimer()
            }
        }
    }
    
    private var buttonBackground: some View {
        Group {
            if model.currentTheme == .minimal {
                Color.black.opacity(0.08)
            } else {
                Color.white.opacity(0.15)
            }
        }
    }
    
    private func cycleTheme() {
        let all = ClockTheme.allCases
        if let idx = all.firstIndex(of: model.currentTheme) {
            let nextIdx = (idx + 1) % all.count
            model.currentTheme = all[nextIdx]
        }
    }
    
    private func resetHideTimer() {
        hideTimer?.invalidate()
        opacity = 1.0
        scheduleHideTimer()
    }
    
    private func scheduleHideTimer() {
        hideTimer?.invalidate()
        hideTimer = Timer.scheduledTimer(withTimeInterval: 2.5, repeats: false) { _ in
            if !isHovered && !showSettings {
                withAnimation {
                    opacity = 0.05 // Subtle faint indicator when idle
                }
            }
        }
    }
    
    private var settingsPopoverView: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("时钟设置")
                .font(.headline)
            
            Divider()
            
            // 12/24 Hour toggle
            Toggle("24小时制", isOn: $model.is24HourFormat)
                .toggleStyle(SwitchToggleStyle())
            
            // Transition duration
            VStack(alignment: .leading, spacing: 4) {
                Text("动画速度: \(String(format: "%.2f", model.transitionDuration))秒")
                    .font(.subheadline)
                Slider(value: $model.transitionDuration, in: 0.2...1.2, step: 0.05)
            }
            
            // Theme picker
            VStack(alignment: .leading, spacing: 6) {
                Text("主题风格")
                    .font(.subheadline)
                Picker("主题", selection: $model.currentTheme) {
                    ForEach(ClockTheme.allCases) { theme in
                        Text(theme.rawValue).tag(theme)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
            }
        }
        .padding(16)
        .frame(width: 260)
    }
}
