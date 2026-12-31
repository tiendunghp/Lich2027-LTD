import Foundation
import SwiftUI

public enum AppTheme: String, CaseIterable, Codable, Identifiable {
    case glass = "glass"
    case darkRoom = "darkroom"
    case light = "light"
    case dark = "dark"
    case giayDo = "giaydo"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .glass: return "Glass (iOS 27)"
        case .darkRoom: return "Dark Room"
        case .light: return "Sáng"
        case .dark: return "Tối"
        case .giayDo: return "Giấy Dó"
        }
    }

    public var isDark: Bool {
        switch self {
        case .glass, .darkRoom, .dark: return true
        case .light, .giayDo: return false
        }
    }
}

public enum AppIconFormat: String, CaseIterable, Codable, Identifiable {
    case classic = "classic"
    case tet2027 = "tet2027"
    case glass = "glass"
    case darkRoom = "darkroom"
    case giayDo = "giaydo"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .classic: return "Cổ Điển Đỏ–Trắng"
        case .tet2027: return "Tết Đỏ–Vàng 2027"
        case .glass: return "Liquid Glass"
        case .darkRoom: return "Dark Room"
        case .giayDo: return "Giấy Dó"
        }
    }
}

public enum HomeWidgetFormat: String, CaseIterable, Codable, Identifiable {
    case glassSmart = "glass_smart"
    case dualSmall = "dual_small"
    case monthMini = "month_mini"
    case photoHero = "photo_hero"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .glassSmart: return "Đồng Hồ + Hẹn + Bloc Hải Phòng"
        case .dualSmall: return "Bộ Đôi Block Nhỏ"
        case .monthMini: return "Lịch Tháng Cỡ Lớn"
        case .photoHero: return "Ảnh Hải Phòng Toàn Khổ"
        }
    }
}

public enum EventKind: String, Codable {
    case solarTask = "event"
    case lunarGio = "gio"
}

public enum RepeatRule: String, Codable, CaseIterable {
    case none = "none"
    case monthly = "monthly"
    case yearlyLunar = "yearly-lunar"
    case yearlySolar = "yearly-solar"

    public var label: String {
        switch self {
        case .none: return "1 lần"
        case .monthly: return "Hàng tháng"
        case .yearlyLunar: return "Hàng năm (Âm lịch)"
        case .yearlySolar: return "Hàng năm (Dương lịch)"
        }
    }
}

public struct CalendarEventItem: Identifiable, Codable, Equatable {
    public var id: UUID
    public var title: String
    public var kind: EventKind
    public var isLunarDate: Bool
    public var day: Int
    public var month: Int
    public var year: Int
    public var hour: Int
    public var minute: Int
    public var repeatRule: RepeatRule
    public var isDone: Bool

    public init(
        id: UUID = UUID(),
        title: String,
        kind: EventKind,
        isLunarDate: Bool,
        day: Int,
        month: Int,
        year: Int,
        hour: Int = 7,
        minute: Int = 0,
        repeatRule: RepeatRule = .none,
        isDone: Bool = false
    ) {
        self.id = id
        self.title = title
        self.kind = kind
        self.isLunarDate = isLunarDate
        self.day = day
        self.month = month
        self.year = year
        self.hour = hour
        self.minute = minute
        self.repeatRule = repeatRule
        self.isDone = isDone
    }

    public var timeString: String {
        String(format: "%02d:%02d", hour, minute)
    }

    /// Resolves this event onto the exact SolarDate for a given solar year (handling Lunar -> Solar mapping).
    public func resolvedSolarDate(forYear targetYear: Int) -> SolarDate? {
        if !isLunarDate {
            if repeatRule == .yearlySolar {
                return SolarDate(day: day, month: month, year: targetYear)
            }
            return SolarDate(day: day, month: month, year: year)
        }
        return VietnameseLunarCalendar.lunarToSolar(day: day, month: month, year: targetYear, isLeapMonth: false)
    }
}

public struct LichBackupFile: Codable {
    public var appVersion: String = "1.0"
    public var exportedAt: Date = Date()
    public var items: [CalendarEventItem]
}
