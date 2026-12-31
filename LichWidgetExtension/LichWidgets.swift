import WidgetKit
import SwiftUI

struct LichTimelineEntry: TimelineEntry {
    let date: Date
    let info: DayCalendarInfo
    let nextEventText: String
}

struct LichTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> LichTimelineEntry {
        let now = Date()
        return LichTimelineEntry(date: now, info: VietnameseLunarCalendar.info(for: now), nextEventText: "Còn 38 ngày Tết Đinh Mùi")
    }

    func getSnapshot(in context: Context, completion: @escaping (LichTimelineEntry) -> Void) {
        completion(placeholder(in: context))
    }

    /// Generates an offline 7-day timeline switching precisely at 00:00 GMT+7 each midnight.
    func getTimeline(in context: Context, completion: @escaping (Timeline<LichTimelineEntry>) -> Void) {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 7 * 3600)!
        let startOfToday = cal.startOfDay(for: Date())
        var entries: [LichTimelineEntry] = []

        for offset in 0..<7 {
            if let entryDate = cal.date(byAdding: .day, value: offset, to: startOfToday) {
                let info = VietnameseLunarCalendar.info(for: entryDate)
                let label = info.daysUntilNextTet == 0
                    ? "Mùng 1 Tết \(info.canChiYear)"
                    : "Còn \(info.daysUntilNextTet) ngày Tết \(info.nextTetYearName)"
                entries.append(LichTimelineEntry(date: entryDate, info: info, nextEventText: label))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct LichWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: LichTimelineEntry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("\(entry.info.weekdayName) | \(entry.info.solar.day)/\(entry.info.solar.month) Dương")
                    .font(.caption.bold())
                Text("\(entry.info.lunar.shortString) (\(entry.info.canChiDay))")
                    .font(.caption2)
                Text(entry.nextEventText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .containerBackground(.clear, for: .widget)

        case .accessoryCircular:
            let progress = Double(entry.info.lunar.day <= 15 ? entry.info.lunar.day : entry.info.lunar.day - 15) / 15.0
            Gauge(value: min(1.0, max(0.05, progress))) {
                Text("ÂL")
            } currentValueLabel: {
                Text("\(entry.info.lunar.day)").font(.headline.bold())
            }
            .gaugeStyle(.accessoryCircular)
            .containerBackground(.clear, for: .widget)

        case .systemSmall:
            VStack(spacing: 4) {
                HStack {
                    Text("THÁNG \(entry.info.solar.month)").font(.caption2.bold()).foregroundStyle(.red)
                    Spacer()
                    Text("\(entry.info.solar.year)").font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(entry.info.solar.day)")
                    .font(.system(size: 54, weight: .black, design: .serif))
                    .foregroundStyle(.red)
                Text(entry.info.weekdayName).font(.caption2.bold())
                Spacer()
                Divider()
                HStack {
                    Text(entry.info.canChiDay).font(.caption2).foregroundStyle(.secondary)
                    Spacer()
                    Text(entry.info.lunar.shortString).font(.caption2.bold()).foregroundStyle(.red)
                }
            }
            .padding(12)
            .containerBackground(Color(red: 0.98, green: 0.96, blue: 0.93), for: .widget)

        default: // .systemMedium & .systemLarge
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(entry.info.weekdayName) · T\(entry.info.solar.month)/\(entry.info.solar.year)")
                        .font(.caption2.bold())
                        .foregroundStyle(.red)
                    Text("\(entry.info.solar.day)")
                        .font(.system(size: 52, weight: .black, design: .serif))
                        .foregroundStyle(.red)
                    Text("\(entry.info.lunar.shortString) · \(entry.info.canChiDay)")
                        .font(.caption.bold())
                    Text("Năm \(entry.info.canChiYear) · \(entry.info.solarTerm)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Divider()
                VStack(alignment: .leading, spacing: 6) {
                    Text("LỊCH SẮP TỚI").font(.caption2.bold()).foregroundStyle(.secondary)
                    Text(entry.nextEventText).font(.caption.bold())
                    Text("Giờ HĐ: \(entry.info.hoangDaoHours)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                    Spacer()
                }
            }
            .padding(14)
            .containerBackground(Color(red: 0.98, green: 0.96, blue: 0.93), for: .widget)
        }
    }
}

@main
struct LichWidgetBundle: WidgetBundle {
    var body: some Widget {
        LichMainWidget()
    }
}

struct LichMainWidget: Widget {
    let kind = "Lich2027MainWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LichTimelineProvider()) { entry in
            LichWidgetView(entry: entry)
        }
        .configurationDisplayName("Lịch Bloc Hải Phòng 2027")
        .description("Hiển thị lịch Dương – Âm chuẩn Việt Nam (GMT+7) trên Màn hình khóa & Màn hình chính.")
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .systemSmall, .systemMedium, .systemLarge])
    }
}
