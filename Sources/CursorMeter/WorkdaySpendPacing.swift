import Foundation

/// Even-split monthly cap across Sunrun workdays (Mon–Fri minus company holidays).
enum WorkdaySpendPacing {
    private static let centralTimeZone = TimeZone(identifier: "America/Chicago")!

    /// Cents allowed through the end of `now`'s local day when the monthly cap is
    /// spread evenly across weekdays in `[cycleStart, cycleEnd)`.
    static func allowanceCentsThroughEndOfToday(
        monthlyLimitCents: Int,
        cycleStart: Date,
        cycleEnd: Date,
        now: Date = Date(),
        timeZone: TimeZone = centralTimeZone
    ) -> Int? {
        guard monthlyLimitCents > 0 else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let cycleFirstDay = calendar.startOfDay(for: cycleStart)
        let cycleEndDay = calendar.startOfDay(for: cycleEnd)
        guard cycleEndDay > cycleFirstDay else { return nil }
        guard let lastCycleDay = calendar.date(byAdding: .day, value: -1, to: cycleEndDay),
              lastCycleDay >= cycleFirstDay else { return nil }

        let today = calendar.startOfDay(for: now)
        guard today >= cycleFirstDay else { return 0 }
        let throughDay = min(today, lastCycleDay)

        let totalWorkdays = countWorkdays(from: cycleFirstDay, through: lastCycleDay, calendar: calendar)
        let elapsedWorkdays = countWorkdays(from: cycleFirstDay, through: throughDay, calendar: calendar)
        guard totalWorkdays > 0, elapsedWorkdays >= 0 else { return nil }

        let allowance = (Decimal(monthlyLimitCents) * Decimal(elapsedWorkdays)) / Decimal(totalWorkdays)
        var rounded = Decimal()
        var input = allowance
        NSDecimalRound(&rounded, &input, 0, .plain)
        return NSDecimalNumber(decimal: rounded).intValue
    }

    static func countWorkdays(from start: Date, through end: Date, calendar: Calendar) -> Int {
        guard start <= end else { return 0 }
        var count = 0
        var day = start
        while day <= end {
            if isWorkday(day, calendar: calendar) {
                count += 1
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return count
    }

    static func isWorkday(_ day: Date, calendar: Calendar) -> Bool {
        let weekday = calendar.component(.weekday, from: day)
        guard (2...6).contains(weekday) else { return false }
        return !SunrunCompanyHolidayCalendar.isCompanyHoliday(day, calendar: calendar)
    }
}