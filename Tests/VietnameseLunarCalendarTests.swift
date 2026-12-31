import XCTest
@testable import Lich2027LTD

final class VietnameseLunarCalendarTests: XCTestCase {
    func testVietnamGMT7HistoricalAndFutureBenchmarks() {
        let cases: [(s: (Int, Int, Int), l: (Int, Int, Int, Bool), note: String)] = [
            ((21, 1, 1985),  (1, 1, 1985, false),  "Tết Ất Sửu 1985 (VN GMT+7 vs CN Feb 20)"),
            ((17, 2, 2007),  (1, 1, 2007, false),  "Tết Đinh Hợi 2007 (VN GMT+7 vs CN Feb 18)"),
            ((22, 1, 2023),  (1, 1, 2023, false),  "Tết Quý Mão 2023"),
            ((10, 2, 2024),  (1, 1, 2024, false),  "Tết Giáp Thìn 2024"),
            ((29, 1, 2025),  (1, 1, 2025, false),  "Tết Ất Tỵ 2025"),
            ((25, 7, 2025),  (1, 6, 2025, true),   "Mùng 1 Tháng 6 Nhuận 2025"),
            ((17, 2, 2026),  (1, 1, 2026, false),  "Tết Bính Ngọ 2026"),
            ((30, 12, 2026), (22, 11, 2026, false),"30/12/2026 = 22/11 Âm"),
            ((31, 12, 2026), (23, 11, 2026, false),"31/12/2026 = 23/11 Âm"),
            ((6, 2, 2027),   (1, 1, 2027, false),  "Tết Đinh Mùi 2027"),
            ((26, 1, 2028),  (1, 1, 2028, false),  "Tết Mậu Thân 2028"),
            ((13, 2, 2029),  (1, 1, 2029, false),  "Tết Kỷ Dậu 2029"),
            ((2, 2, 2030),   (1, 1, 2030, false),  "Tết Canh Tuất 2030 (VN GMT+7 vs CN Feb 3)")
        ]

        for c in cases {
            let got = VietnameseLunarCalendar.solarToLunar(day: c.s.0, month: c.s.1, year: c.s.2)
            XCTAssertEqual(got.day, c.l.0, c.note)
            XCTAssertEqual(got.month, c.l.1, c.note)
            XCTAssertEqual(got.year, c.l.2, c.note)
            XCTAssertEqual(got.isLeapMonth, c.l.3, c.note)

            let rev = VietnameseLunarCalendar.lunarToSolar(day: got.day, month: got.month, year: got.year, isLeapMonth: got.isLeapMonth)
            XCTAssertEqual(rev, SolarDate(day: c.s.0, month: c.s.1, year: c.s.2), "Round-trip failed for \(c.note)")
        }
    }

    func testFullRoundTrip1900To2100() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 7 * 3600)!
        var current = SolarDate(day: 1, month: 1, year: 1900).date
        let end = SolarDate(day: 31, month: 12, year: 2100).date

        while current <= end {
            let comps = cal.dateComponents([.day, .month, .year], from: current)
            let d = comps.day!, m = comps.month!, y = comps.year!
            let lunar = VietnameseLunarCalendar.solarToLunar(day: d, month: m, year: y)
            let back = VietnameseLunarCalendar.lunarToSolar(day: lunar.day, month: lunar.month, year: lunar.year, isLeapMonth: lunar.isLeapMonth)
            XCTAssertEqual(back, SolarDate(day: d, month: m, year: y))
            current = cal.date(byAdding: .day, value: 1, to: current)!
        }
    }
}
