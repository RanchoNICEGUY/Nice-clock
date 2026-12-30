import Foundation

struct ClockReadout: Equatable {
    let digits: [Int]
    let label: String

    init(date: Date, calendar: Calendar = .current, is24Hour: Bool) {
        let components = calendar.dateComponents([.hour, .minute, .second], from: date)
        self.init(hour: components.hour ?? 0, minute: components.minute ?? 0,
                  second: components.second ?? 0, is24Hour: is24Hour)
    }

    // 预览只接受固定宽度的 ASCII 时间，避免地区格式和日期自动进位带来的歧义。
    init?(time: String, is24Hour: Bool) {
        let bytes = Array(time.utf8)
        guard bytes.count == 8, bytes[2] == 58, bytes[5] == 58 else { return nil }
        func pair(_ index: Int) -> Int? {
            guard (48...57).contains(bytes[index]), (48...57).contains(bytes[index + 1]) else {
                return nil
            }
            return Int(bytes[index] - 48) * 10 + Int(bytes[index + 1] - 48)
        }
        guard let hour = pair(0), hour < 24,
              let minute = pair(3), minute < 60,
              let second = pair(6), second < 60 else { return nil }
        self.init(hour: hour, minute: minute, second: second, is24Hour: is24Hour)
    }

    private init(hour: Int, minute: Int, second: Int, is24Hour: Bool) {
        let displayHour = is24Hour ? hour : (hour % 12 == 0 ? 12 : hour % 12)
        digits = [displayHour / 10, displayHour % 10, minute / 10, minute % 10, second / 10, second % 10]
        let period = is24Hour ? "" : (hour < 12 ? "上午 " : "下午 ")
        label = period + String(format: "%02d:%02d:%02d", displayHour, minute, second)
    }
}
