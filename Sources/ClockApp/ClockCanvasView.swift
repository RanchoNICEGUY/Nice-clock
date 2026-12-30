import SwiftUI

struct ClockCanvasView: View {
    @ObservedObject var model: ClockDataModel

    var body: some View {
        let theme = model.currentTheme
        let frame = model.frame
        ZStack {
            theme.backgroundColor.cornerRadius(ClockLayout.cornerRadius)
            Canvas { context, size in
                let grid = ClockLayout(size: size)
                let style = StrokeStyle(lineWidth: grid.lineWidth, lineCap: .round, lineJoin: .round)
                for (index, value) in frame.values.enumerated() {
                    let dial = grid.dial(at: index, value: value)
                    if let glow = theme.glowColor {
                        var path = Path()
                        path.move(to: dial.minute)
                        path.addLine(to: dial.center)
                        path.addLine(to: dial.hour)
                        context.stroke(path, with: .color(glow),
                                       style: StrokeStyle(lineWidth: grid.lineWidth * 1.6,
                                                          lineCap: .round, lineJoin: .round))
                    }
                    var minute = Path()
                    minute.move(to: dial.center)
                    minute.addLine(to: dial.minute)
                    context.stroke(minute, with: .color(theme.handColor), style: style)
                    var hour = Path()
                    hour.move(to: dial.center)
                    hour.addLine(to: dial.hour)
                    context.stroke(hour, with: .color(theme.hourHandColor), style: style)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("当前时间")
        .accessibilityValue(frame.label)
    }
}
