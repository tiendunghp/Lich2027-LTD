import Foundation
import UserNotifications

/// Rolling 45-day Local Notification Scheduler staying safely under iOS's 64-pending-notification cap.
/// Automatically schedules:
/// - Rằm (15th) & Mùng 1 (1st) alerts: 19:00 the evening before + 07:00 the morning of.
/// - Family Ancestor Anniversaries (Ngày Giỗ): 7 days before, 1 day before (19:00), and morning of (07:00).
/// - Daily Solar Appointments & Tasks: exact scheduled time.
public final class NotificationScheduler {
    public static let shared = NotificationScheduler()
    private init() {}

    public func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    public func rescheduleRollingWindow(items: [CalendarEventItem], daysAhead: Int = 45) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        var scheduledCount = 0
        let maxPending = 60 // Keep safety margin below iOS 64 limit
        let today = Date()
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 7 * 3600)!

        for offset in 0..<daysAhead {
            guard scheduledCount < maxPending,
                  let targetDate = cal.date(byAdding: .day, value: offset, to: today) else { break }
            let info = VietnameseLunarCalendar.info(for: targetDate)

            // 1. Automatic Rằm & Mùng 1 alerts
            if info.lunar.day == 1 || info.lunar.day == 15 {
                let label = info.lunar.day == 1 ? "Mùng 1 tháng \(info.lunar.month) Âm" : "Rằm tháng \(info.lunar.month) Âm"
                if offset >= 1, let eve = cal.date(byAdding: .day, value: -1, to: targetDate), scheduledCount < maxPending {
                    schedule(id: "lunar-eve-\(info.solar.year)-\(info.solar.month)-\(info.solar.day)",
                             title: "Ngày mai là \(label)",
                             body: "Nhớ chuẩn bị hoa quả thắp hương sáng mai.",
                             date: eve, hour: 19, minute: 0)
                    scheduledCount += 1
                }
                if scheduledCount < maxPending {
                    schedule(id: "lunar-day-\(info.solar.year)-\(info.solar.month)-\(info.solar.day)",
                             title: "Hôm nay \(label)",
                             body: "Chúc gia đình bình an, vạn sự hanh thông.",
                             date: targetDate, hour: 7, minute: 0)
                    scheduledCount += 1
                }
            }

            // 2. User Ancestor Anniversaries & Daily Tasks
            for item in items where !item.isDone && scheduledCount < maxPending {
                let matches: Bool
                if item.isLunarDate {
                    matches = (info.lunar.day == item.day && info.lunar.month == item.month && !info.lunar.isLeapMonth)
                } else {
                    matches = (info.solar.day == item.day && info.solar.month == item.month && (item.repeatRule != .none || info.solar.year == item.year))
                }
                guard matches else { continue }

                if item.kind == .lunarGio {
                    // 7 days before + 1 day before (19:00) + morning of
                    if offset >= 7, let weekBefore = cal.date(byAdding: .day, value: -7, to: targetDate), scheduledCount < maxPending {
                        schedule(id: "gio-7d-\(item.id)-\(info.solar.year)",
                                 title: "Còn 1 tuần: \(item.title)",
                                 body: "\(item.day)/\(item.month) Âm → \(info.solar.day)/\(info.solar.month)/\(info.solar.year) Dương.",
                                 date: weekBefore, hour: 9, minute: 0)
                        scheduledCount += 1
                    }
                    if offset >= 1, let dayBefore = cal.date(byAdding: .day, value: -1, to: targetDate), scheduledCount < maxPending {
                        schedule(id: "gio-1d-\(item.id)-\(info.solar.year)",
                                 title: "Ngày mai: \(item.title)",
                                 body: "\(item.day)/\(item.month) Âm (\(info.weekdayName), \(info.solar.day)/\(info.solar.month)/\(info.solar.year)).",
                                 date: dayBefore, hour: 19, minute: 0)
                        scheduledCount += 1
                    }
                }

                if scheduledCount < maxPending {
                    schedule(id: "item-\(item.id)-\(info.solar.year)-\(info.solar.month)-\(info.solar.day)",
                             title: "\(item.timeString) \(item.title)",
                             body: "Hôm nay, \(info.weekdayName) \(info.solar.day)/\(info.solar.month)/\(info.solar.year) (\(info.lunar.shortString)).",
                             date: targetDate, hour: item.hour, minute: item.minute)
                    scheduledCount += 1
                }
            }
        }
    }

    private func schedule(id: String, title: String, body: String, date: Date, hour: Int, minute: Int) {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 7 * 3600)!
        var comps = cal.dateComponents([.year, .month, .day], from: date)
        comps.hour = hour
        comps.minute = minute

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let req = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }
}
