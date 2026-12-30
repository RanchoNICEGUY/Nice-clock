import Foundation

/// 桌面 Canvas 和离线预览都使用这一组坐标。
struct ClockLayout {
    struct Dial {
        let center: CGPoint
        let minute: CGPoint
        let hour: CGPoint
    }

    static let initialSize = CGSize(width: 820, height: 240)
    static let cornerRadius: CGFloat = 18
    let lineWidth: CGFloat
    private let step: CGFloat
    private let origin: CGPoint

    init(size: CGSize) {
        let scale = min(max(10, size.width - 48) / CGFloat(ClockFace.totalCols * 2),
                        max(10, size.height - 40) / CGFloat(ClockFace.totalRows * 2))
        lineWidth = max(2.5, scale * 0.32)
        step = scale * 2
        origin = CGPoint(x: (size.width - CGFloat(ClockFace.totalCols - 1) * step) / 2,
                         y: (size.height - CGFloat(ClockFace.totalRows - 1) * step) / 2)
    }

    func dial(at index: Int, value: Double) -> Dial {
        let digit = index / ClockFace.dialsPerDigit
        let offset = index % ClockFace.dialsPerDigit
        let column = ClockFace.colStarts[digit] + offset / ClockFace.totalRows
        let row = ClockFace.totalRows - 1 - offset % ClockFace.totalRows
        let center = CGPoint(x: origin.x + CGFloat(column) * step, y: origin.y + CGFloat(row) * step)
        let radius = step * 0.49
        func end(_ turns: Double, _ length: CGFloat) -> CGPoint {
            let angle = value * 2 * Double.pi / turns
            return CGPoint(x: center.x + radius * length * sin(angle),
                           y: center.y - radius * length * cos(angle))
        }
        return Dial(center: center, minute: end(60, 1), hour: end(720, 0.8))
    }
}
