import Foundation

/// Sunrun paid **company** holidays (not flexible-holiday options). Dates are US Central
/// calendar days from the annual holiday schedule on Current.
enum SunrunCompanyHolidayCalendar {
    /// Company holiday dates for `year`, as start-of-day keys in the given calendar.
    static func holidayDays(for year: Int, calendar: Calendar) -> Set<Date> {
        guard let monthDays = schedules[year] else { return [] }
        return Set(monthDays.compactMap { monthDay in
            var parts = DateComponents()
            parts.year = year
            parts.month = monthDay.0
            parts.day = monthDay.1
            return calendar.date(from: parts).map { calendar.startOfDay(for: $0) }
        })
    }

    static func isCompanyHoliday(_ day: Date, calendar: Calendar) -> Bool {
        let start = calendar.startOfDay(for: day)
        let year = calendar.component(.year, from: start)
        return holidayDays(for: year, calendar: calendar).contains(start)
    }

    /// Month/day pairs — observed company closure days for mainland US.
    private static let schedules: [Int: [(Int, Int)]] = [
        2026: [
            (1, 1), (1, 19), (2, 16), (5, 25), (7, 3), (9, 7),
            (11, 26), (11, 27), (12, 24), (12, 25),
        ],
    ]
}