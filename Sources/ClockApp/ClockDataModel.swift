import Foundation
import Combine

/// 动画使用单调时间，读数使用当地墙上时间。用户校时不会打断插值。
struct ClockTransition {
    let start: [Double]
    let target: [Double]
    let began: TimeInterval
    let duration: TimeInterval

    func values(at now: TimeInterval) -> [Double] {
        guard duration > 0, now < began + duration else { return target }
        guard now > began else { return start }
        let t = (now - began) / duration
        // 保留原项目的指数缓动公式。
        let ease = (1 - exp(-10 * t)) / (1 - exp(-10.0))
        return zip(start, target).map { a, b in a + (b - a) * ease }
    }

    func nextDelay(at now: TimeInterval, wallSeconds: TimeInterval) -> TimeInterval {
        let toSecond = floor(wallSeconds) + 1 - wallSeconds
        let toEnd = began + duration - now
        guard duration > 0, toEnd > 0 else { return toSecond }
        return min(1.0 / 60.0, toSecond, toEnd)
    }
}

struct ClockFrame: Equatable {
    var values: [Double]
    var label: String
}

final class ClockDataModel: ObservableObject {
    @Published private(set) var frame: ClockFrame
    @Published var currentTheme: ClockTheme = .minimal
    @Published var is24HourFormat = true {
        didSet { if is24HourFormat != oldValue { refresh(force: true) } }
    }
    @Published var isAlwaysOnTop = false
    @Published var transitionDuration: Double = 0.65
    var reduceMotion = false {
        didSet { if reduceMotion != oldValue { refresh(force: true, snap: true) } }
    }

    private var timer: Timer?
    private var transition: ClockTransition
    private var previousSecond: TimeInterval?
    private var running = false

    init(initial: ClockReadout = ClockReadout(date: Date(), is24Hour: true)) {
        let values = ClockFace.values(for: initial)
        frame = ClockFrame(values: values, label: initial.label)
        transition = ClockTransition(start: values, target: values, began: 0, duration: 0)
    }

    func startClockTimer() {
        running = true
        refresh(force: true, snap: true)
    }

    func stopClockTimer() {
        running = false
        timer?.invalidate()
        timer = nil
    }

    deinit { timer?.invalidate() }

    private func refresh(force: Bool = false, snap: Bool = false) {
        guard running else { return }
        timer?.invalidate()
        let date = Date()
        let wall = date.timeIntervalSince1970
        let now = ProcessInfo.processInfo.systemUptime
        let second = floor(wall)
        var label = frame.label
        if force || previousSecond != second {
            let readout = ClockReadout(date: date, is24Hour: is24HourFormat)
            let target = ClockFace.values(for: readout)
            let jump = previousSecond.map { abs($0 - second) > 1 } ?? true
            let start = transition.values(at: now)
            let instant = snap || jump || reduceMotion || start == target
            transition = ClockTransition(start: start, target: target, began: now,
                                         duration: instant ? 0 : transitionDuration)
            previousSecond = second
            label = readout.label
        }
        // 每帧最多发布一次。静止时不再按帧唤醒，直接等到下一秒。
        let next = ClockFrame(values: transition.values(at: now), label: label)
        if frame != next { frame = next }
        let interval = transition.nextDelay(at: now, wallSeconds: wall)
        let tick = Timer(fire: date.addingTimeInterval(max(0.001, interval)), interval: 0, repeats: false) { [weak self] _ in
            self?.refresh()
        }
        timer = tick
        RunLoop.main.add(tick, forMode: .common)
    }
}
