import Foundation

enum ClockCommand: Equatable {
    case app
    case help
    case preview(ClockReadout)
    case invalid

    static let usage = """
    ClockApp                             启动桌面时钟
    ClockApp --preview HH:MM:SS [--12h]  输出指定时刻的 SVG 到标准输出，不打开窗口
    ClockApp --help                      查看帮助
    输入使用 24 小时制，范围为 00:00:00 到 23:59:59。
    """

    init(arguments: [String]) {
        if arguments.isEmpty || (arguments.count == 1 && arguments[0].hasPrefix("-psn_")) {
            self = .app
        } else if arguments == ["--help"] || arguments == ["-h"] {
            self = .help
        } else if (arguments.count == 2 || (arguments.count == 3 && arguments[2] == "--12h")),
                  arguments[0] == "--preview",
                  let value = ClockReadout(time: arguments[1], is24Hour: arguments.count == 2) {
            self = .preview(value)
        } else {
            self = .invalid
        }
    }
}

enum ClockPreview {
    static func svg(for readout: ClockReadout) -> String {
        let size = ClockLayout.initialSize
        let layout = ClockLayout(size: size)
        func number(_ value: CGFloat) -> String {
            // 保留百分之一像素，避免小数点受系统区域设置影响。
            String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), Double(value))
        }
        func coords(_ point: CGPoint) -> String { "\(number(point.x)) \(number(point.y))" }
        let width = Int(size.width)
        let height = Int(size.height)
        var parts = [
            #"<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 \#(width) \#(height)" width="\#(width)" height="\#(height)" role="img" aria-labelledby="time">"#,
            "  <title id=\"time\">Nice Clock · \(readout.label)</title>",
            #"  <rect width="\#(width)" height="\#(height)" rx="\#(Int(ClockLayout.cornerRadius))" fill="white" fill-opacity="0.96"/>"#,
            #"  <g fill="none" stroke="black" stroke-width="\#(number(layout.lineWidth))" stroke-linecap="round">"#
        ]
        for (index, value) in ClockFace.values(for: readout).enumerated() {
            let dial = layout.dial(at: index, value: value)
            let center = coords(dial.center)
            let path = "M\(center) L\(coords(dial.minute)) M\(center) L\(coords(dial.hour))"
            parts.append("    <path d=\"\(path)\"/>")
        }
        parts += ["  </g>", "</svg>"]
        return parts.joined(separator: "\n")
    }
}
