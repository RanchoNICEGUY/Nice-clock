import SwiftUI

public enum ClockTheme: String, CaseIterable, Identifiable {
    case minimal = "Desmos White"
    case oled = "OLED Dark"
    case glass = "Frosted Glass"
    case cyberpunk = "Cyberpunk"
    case matrix = "Matrix Green"
    case gold = "Luxury Gold"
    
    public var id: String { rawValue }
    
    public var backgroundColor: Color {
        switch self {
        case .minimal:
            return Color.white.opacity(0.96)
        case .oled:
            return Color(red: 0.05, green: 0.05, blue: 0.07).opacity(0.95)
        case .glass:
            return Color.black.opacity(0.40)
        case .cyberpunk:
            return Color(red: 0.07, green: 0.04, blue: 0.12).opacity(0.95)
        case .matrix:
            return Color(red: 0.02, green: 0.07, blue: 0.03).opacity(0.95)
        case .gold:
            return Color(red: 0.06, green: 0.06, blue: 0.08).opacity(0.95)
        }
    }
    
    public var handColor: Color {
        switch self {
        case .minimal:
            return Color.black
        case .oled:
            return Color.white
        case .glass:
            return Color.white
        case .cyberpunk:
            return Color(red: 0.0, green: 0.95, blue: 1.0)
        case .matrix:
            return Color(red: 0.0, green: 1.0, blue: 0.4)
        case .gold:
            return Color(red: 1.0, green: 0.84, blue: 0.42)
        }
    }
    
    public var hourHandColor: Color {
        switch self {
        case .minimal:
            return Color.black
        case .cyberpunk:
            return Color(red: 1.0, green: 0.2, blue: 0.6)
        default:
            return handColor
        }
    }
    
    public var glowColor: Color? {
        switch self {
        case .cyberpunk:
            return Color(red: 0.0, green: 0.95, blue: 1.0).opacity(0.5)
        case .matrix:
            return Color(red: 0.0, green: 1.0, blue: 0.4).opacity(0.4)
        case .gold:
            return Color(red: 1.0, green: 0.84, blue: 0.42).opacity(0.35)
        default:
            return nil
        }
    }
}
