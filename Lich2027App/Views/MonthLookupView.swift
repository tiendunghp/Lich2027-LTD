import SwiftUI

/// Full 1900 - 2100 Vietnamese Lunar & Solar Month Lookup (GMT+7 exact).
struct MonthLookupView: View {
    @EnvironmentObject var store: AppStore
    @Binding var selectedDate: Date

    @State private var displayYear: Int = 2027
    @State private var displayMonth: Int = 2
    @State private var selectedDay: Int = 6

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let headers = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]

    private var selectedInfo: DayCalendarInfo {
        let maxD = VietnameseLunarCalendar.daysInSolarMonth(month: displayMonth, year: displayYear)
        return VietnameseLunarCalendar.info(day: min(selectedDay, maxD), month: displayMonth, year: displayYear)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Month & Year Picker (1900 - 2100)
                    HStack {
                        Button { shiftMonth(-1) } label: {
                            Image(systemName: "chevron.left").bold().padding(8)
                        }
                        Spacer()
                        HStack(spacing: 8) {
                            Text("Tháng \(displayMonth)")
                                .font(.headline.bold())
                            Picker("Năm", selection: $displayYear) {
                                ForEach(1900...2100, id: \.self) { yr in
                                    Text("\(yr)").tag(yr)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                        Spacer()
                        Button { shiftMonth(1) } label: {
                            Image(systemName: "chevron.right").bold().padding(8)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

                    // Calendar Grid
                    VStack(spacing: 8) {
                        LazyVGrid(columns: columns, spacing: 6) {
                            ForEach(Array(headers.enumerated()), id: \.offset) { idx, title in
                                Text(title)
                                    .font(.caption2.bold())
                                    .foregroundStyle(idx == 6 ? .red : .secondary)
                            }
                        }

                        LazyVGrid(columns: columns, spacing: 6) {
                            ForEach(0..<leadingBlankCount(), id: \.self) { _ in
                                Color.clear.frame(height: 44)
                            }

                            ForEach(1...VietnameseLunarCalendar.daysInSolarMonth(month: displayMonth, year: displayYear), id: \.self) { day in
                                let info = VietnameseLunarCalendar.info(day: day, month: displayMonth, year: displayYear)
                                let isSelected = day == selectedDay
                                let isSpecial = info.lunar.day == 1 || info.lunar.day == 15

                                Button {
                                    selectedDay = day
                                    selectedDate = info.solar.date
                                } label: {
                                    VStack(spacing: 2) {
                                        Text("\(day)")
                                            .font(.subheadline.bold())
                                            .foregroundStyle(isSelected ? .white : (info.isSunday ? .red : .primary))
                                        Text(info.lunar.compactCellString)
                                            .font(.system(size: 10, weight: isSpecial ? .bold : .regular))
                                            .foregroundStyle(isSelected ? .white.opacity(0.9) : (isSpecial ? .red : .secondary))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .background(isSelected ? Color(red: 0.78, green: 0.16, blue: 0.16) : Color.clear, in: RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(12)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))

                    // Exact Selected Date Card
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("\(selectedInfo.weekdayName), \(selectedInfo.solar.day)/\(selectedInfo.solar.month)/\(selectedInfo.solar.year)")
                                .font(.headline)
                            Spacer()
                            Text("GMT+7")
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.red.opacity(0.15), in: Capsule())
                                .foregroundStyle(.red)
                        }
                        Text("\(selectedInfo.lunar.shortString) · Năm \(selectedInfo.canChiYear)")
                            .font(.subheadline.bold())
                            .foregroundStyle(.red)
                        Text("Ngày \(selectedInfo.canChiDay) · Tháng \(selectedInfo.canChiMonth) · \(selectedInfo.solarTerm)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("Giờ hoàng đạo: \(selectedInfo.hoangDaoHours)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))

                    // Quick Verification Jumps (1985, 2007, 2025 Leap, 2027 Tet, 2030 GMT+7)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tra cứu nhanh các mốc chuẩn GMT+7 (1900 – 2100)")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                quickJumpButton("Tết 1985 (21/01)", y: 1985, m: 1, d: 21)
                                quickJumpButton("Tết 2007 (17/02)", y: 2007, m: 2, d: 17)
                                quickJumpButton("T6 Nhuận 2025", y: 2025, m: 7, d: 25)
                                quickJumpButton("Tết 2027 (06/02)", y: 2027, m: 2, d: 6)
                                quickJumpButton("Tết 2030 (02/02)", y: 2030, m: 2, d: 2)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Lịch Tháng (1900–2100)")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                let info = VietnameseLunarCalendar.info(for: selectedDate)
                displayYear = info.solar.year
                displayMonth = info.solar.month
                selectedDay = info.solar.day
            }
        }
    }

    private func quickJumpButton(_ title: String, y: Int, m: Int, d: Int) -> some View {
        Button(title) {
            displayYear = y
            displayMonth = m
            selectedDay = d
            selectedDate = SolarDate(day: d, month: m, year: y).date
        }
        .font(.caption.bold())
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private func shiftMonth(_ delta: Int) {
        var m = displayMonth + delta
        var y = displayYear
        if m < 1 { m = 12; y = max(1900, y - 1) }
        if m > 12 { m = 1; y = min(2100, y + 1) }
        displayMonth = m
        displayYear = y
        selectedDay = min(selectedDay, VietnameseLunarCalendar.daysInSolarMonth(month: m, year: y))
    }

    private func leadingBlankCount() -> Int {
        let first = VietnameseLunarCalendar.info(day: 1, month: displayMonth, year: displayYear)
        let weekdaySun0 = (first.lunar.julianDay + 1) % 7
        return weekdaySun0 == 0 ? 6 : weekdaySun0 - 1
    }
}
