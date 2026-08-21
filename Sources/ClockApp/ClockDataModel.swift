import Foundation
import Combine

public struct ClockState {
    public var currentVal: Double
    public var startVal: Double
    public var targetVal: Double
    
    public init(val: Double = 458) {
        self.currentVal = val
        self.startVal = val
        self.targetVal = val
    }
}

public class ClockDataModel: ObservableObject {
    // 10 digits pattern delta from Desmos formula (24 values each -> 24 clocks per digit: 4 cols x 6 rows)
    public static let delta: [[Double]] = [
        [180,360,360,360,360,375,165,180,360,360,375,165,165,540,360,360,345,165,540,360,360,360,360,345], // 0
        [180,375,458,458,180,375,165,540,360,360,345,165,165,180,360,360,360,345,540,345,458,458,458,458], // 1
        [180,360,360,375,180,375,165,180,375,165,165,165,165,165,165,540,345,165,540,345,540,360,360,345], // 2
        [180,375,458,458,180,375,165,165,180,375,165,165,165,540,345,540,345,165,540,360,360,360,360,345], // 3
        [458,458,180,360,360,375,458,458,165,180,360,345,180,360,345,540,360,375,540,360,360,360,360,345], // 4
        [180,375,180,360,360,375,165,165,165,180,375,165,165,540,345,165,165,165,540,360,360,345,540,345], // 5
        [180,360,360,360,360,375,165,180,375,180,375,165,165,540,345,165,165,165,540,360,360,345,540,345], // 6
        [458,458,458,458,180,375,458,458,458,458,165,165,180,360,360,360,345,165,540,360,360,360,360,345], // 7
        [180,360,360,360,360,375,165,180,375,180,375,165,165,540,345,540,345,165,540,360,360,360,360,345], // 8
        [180,375,180,360,360,375,165,165,165,180,375,165,165,540,345,540,345,165,540,360,360,360,360,345]  // 9
    ]
    
    // Column start positions for the 6 digits: H1, H2, [gap], M1, M2, [gap], S1, S2
    public static let colStarts = [0, 4, 9, 13, 18, 22]
    public static let totalCols = 26
    public static let totalRows = 6
    
    // 6 digits x 24 clocks = 144 clocks total
    @Published public var clockStates: [ClockState]
    @Published public var currentTheme: ClockTheme = .minimal
    @Published public var is24HourFormat: Bool = true
    @Published public var isAlwaysOnTop: Bool = false
    @Published public var transitionDuration: Double = 0.65 // Transition duration in seconds
    
    private var timer: Timer?
    private var animationStartTime: Date = Date()
    private var lastDigits: [Int] = [-1, -1, -1, -1, -1, -1]
    
    public init() {
        self.clockStates = Array(repeating: ClockState(), count: 144)
        startClockTimer()
    }
    
    public func startClockTimer() {
        updateTimeTargets(forceUpdate: true)
        
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tickAnimation()
        }
    }
    
    public func stopClockTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func updateTimeTargets(forceUpdate: Bool = false) {
        let date = Date()
        let calendar = Calendar.current
        
        let hour = calendar.component(.hour, from: date)
        let displayHour = is24HourFormat ? hour : (hour % 12 == 0 ? 12 : hour % 12)
        let minute = calendar.component(.minute, from: date)
        let second = calendar.component(.second, from: date)
        
        let d0 = displayHour / 10
        let d1 = displayHour % 10
        let d2 = minute / 10
        let d3 = minute % 10
        let d4 = second / 10
        let d5 = second % 10
        
        let currentDigits = [d0, d1, d2, d3, d4, d5]
        
        var changed = forceUpdate
        if !changed {
            for i in 0..<6 {
                if currentDigits[i] != lastDigits[i] {
                    changed = true
                    break
                }
            }
        }
        
        if changed {
            lastDigits = currentDigits
            animationStartTime = Date()
            
            for digitIndex in 0..<6 {
                let digitVal = currentDigits[digitIndex]
                let deltaVals = ClockDataModel.delta[digitVal]
                
                for idx in 0..<24 {
                    let globalClockIndex = digitIndex * 24 + idx
                    let targetVal = deltaVals[idx]
                    
                    var state = clockStates[globalClockIndex]
                    state.startVal = state.currentVal
                    state.targetVal = targetVal
                    clockStates[globalClockIndex] = state
                }
            }
        }
    }
    
    private func tickAnimation() {
        updateTimeTargets(forceUpdate: false)
        
        let elapsed = Date().timeIntervalSince(animationStartTime)
        let t = min(1.0, max(0.0, elapsed / transitionDuration))
        
        // Easing formula from Desmos: (1 - exp(-10 * t)) / (1 - exp(-10))
        let easeVal: Double
        if t >= 1.0 {
            easeVal = 1.0
        } else {
            let expFactor = 1.0 - exp(-10.0 * t)
            let expMax = 1.0 - exp(-10.0)
            easeVal = expFactor / expMax
        }
        
        for i in 0..<144 {
            var state = clockStates[i]
            // Direct kinetic interpolation of clock time value
            state.currentVal = state.startVal + (state.targetVal - state.startVal) * easeVal
            clockStates[i] = state
        }
    }
}
