import Foundation
import SwiftUI
import WidgetKit

@MainActor
public final class AppStore: ObservableObject {
    public static let appGroupID = "group.com.letiendung.lich2027"
    private let itemsKey = "lich2027_items_v1"
    private let themeKey = "lich2027_theme_v1"
    private let iconFormatKey = "lich2027_icon_format_v1"
    private let iconModeKey = "lich2027_icon_mode_v1"
    private let widgetFormatKey = "lich2027_widget_format_v1"
    private let landmarkIdxKey = "lich2027_landmark_idx_v1"
    private let albumImageFilename = "custom_album_bg.jpg"

    @Published public var items: [CalendarEventItem] = [] {
        didSet { persistItems() }
    }
    @Published public var theme: AppTheme = .glass {
        didSet { defaults.set(theme.rawValue, forKey: themeKey); reloadWidgets() }
    }
    @Published public var iconFormat: AppIconFormat = .tet2027 {
        didSet { defaults.set(iconFormat.rawValue, forKey: iconFormatKey) }
    }
    @Published public var dynamicIconShowLunar: Bool = true {
        didSet { defaults.set(dynamicIconShowLunar, forKey: iconModeKey) }
    }
    @Published public var homeWidgetFormat: HomeWidgetFormat = .glassSmart {
        didSet { defaults.set(homeWidgetFormat.rawValue, forKey: widgetFormatKey); reloadWidgets() }
    }
    @Published public var selectedLandmarkIndex: Int = 0 {
        didSet { defaults.set(selectedLandmarkIndex, forKey: landmarkIdxKey); reloadWidgets() }
    }
    @Published public var customAlbumImageData: Data? = nil

    private var defaults: UserDefaults {
        UserDefaults(suiteName: Self.appGroupID) ?? .standard
    }

    public init() {
        loadAll()
    }

    private func loadAll() {
        if let raw = defaults.string(forKey: themeKey), let t = AppTheme(rawValue: raw) { theme = t }
        if let raw = defaults.string(forKey: iconFormatKey), let f = AppIconFormat(rawValue: raw) { iconFormat = f }
        if defaults.object(forKey: iconModeKey) != nil { dynamicIconShowLunar = defaults.bool(forKey: iconModeKey) }
        if let raw = defaults.string(forKey: widgetFormatKey), let wf = HomeWidgetFormat(rawValue: raw) { homeWidgetFormat = wf }
        selectedLandmarkIndex = defaults.integer(forKey: landmarkIdxKey) % HaiPhongGallery.landmarks.count

        if let data = defaults.data(forKey: itemsKey),
           let decoded = try? JSONDecoder().decode([CalendarEventItem].self, from: data) {
            items = decoded
        } else {
            items = Self.sampleItems()
        }

        if let url = albumFileURL(), let data = try? Data(contentsOf: url) {
            customAlbumImageData = data
        }
    }

    private func persistItems() {
        if let data = try? JSONEncoder().encode(items) {
            defaults.set(data, forKey: itemsKey)
            reloadWidgets()
            NotificationScheduler.shared.rescheduleRollingWindow(items: items)
        }
    }

    public func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Album Background Persistence
    public func saveAlbumPhoto(_ data: Data) {
        customAlbumImageData = data
        if let url = albumFileURL() {
            try? data.write(to: url, options: .atomic)
        }
        reloadWidgets()
    }

    public func clearAlbumPhoto() {
        customAlbumImageData = nil
        if let url = albumFileURL() {
            try? FileManager.default.removeItem(at: url)
        }
        reloadWidgets()
    }

    private func albumFileURL() -> URL? {
        let base = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupID)
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        return base?.appendingPathComponent(albumImageFilename)
    }

    // MARK: - Backup & Merge Restore (.lich JSON)
    public func exportBackupData() throws -> Data {
        let payload = LichBackupFile(items: items)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(payload)
    }

    public func previewRestore(from data: Data) throws -> (newGio: Int, newTasks: Int, incoming: [CalendarEventItem]) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let backup = try decoder.decode(LichBackupFile.self, from: data)
        let existingKeys = Set(items.map { "\($0.title)|\($0.day)|\($0.month)|\($0.isLunarDate)" })
        let missing = backup.items.filter { !existingKeys.contains("\($0.title)|\($0.day)|\($0.month)|\($0.isLunarDate)") }
        let newGio = missing.filter { $0.kind == .lunarGio }.count
        let newTasks = missing.filter { $0.kind == .solarTask }.count
        return (newGio, newTasks, missing)
    }

    public func mergeRestore(_ incoming: [CalendarEventItem]) {
        items.append(contentsOf: incoming)
    }

    // MARK: - Default Seed Data
    public static func sampleItems() -> [CalendarEventItem] {
        [
            CalendarEventItem(title: "Giỗ Bà nội (Bên Nội)", kind: .lunarGio, isLunarDate: true, day: 23, month: 11, year: 2026, hour: 7, minute: 0, repeatRule: .yearlyLunar),
            CalendarEventItem(title: "Gặp khách hàng", kind: .solarTask, isLunarDate: false, day: 30, month: 12, year: 2026, hour: 10, minute: 0),
            CalendarEventItem(title: "Khám răng", kind: .solarTask, isLunarDate: false, day: 30, month: 12, year: 2026, hour: 14, minute: 0),
            CalendarEventItem(title: "Nộp báo cáo cuối năm", kind: .solarTask, isLunarDate: false, day: 31, month: 12, year: 2026, hour: 9, minute: 0)
        ]
    }
}
