import XCTest
@testable import CursorMeter

final class WorkdaySpendPacingTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Chicago")!
        return calendar
    }

    func testEvenSplitThroughFirstWeekday() throws {
        let cycleStart = try date("2026-12-01")
        let cycleEnd = try date("2027-01-01")
        let now = try date("2026-12-01")
        let allowance = WorkdaySpendPacing.allowanceCentsThroughEndOfToday(
            monthlyLimitCents: 40_000,
            cycleStart: cycleStart,
            cycleEnd: cycleEnd,
            now: now,
            timeZone: calendar.timeZone
        )
        let total = WorkdaySpendPacing.countWorkdays(
            from: calendar.startOfDay(for: cycleStart),
            through: calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: cycleEnd))!,
            calendar: calendar
        )
        XCTAssertEqual(total, 21)
        var rounded = Decimal()
        var fraction = Decimal(40_000) / Decimal(total)
        NSDecimalRound(&rounded, &fraction, 0, .plain)
        XCTAssertEqual(allowance, NSDecimalNumber(decimal: rounded).intValue)
    }

    func testWeekendDoesNotIncreaseAllowancePastFriday() throws {
        let cycleStart = try date("2026-12-01")
        let cycleEnd = try date("2027-01-01")
        let friday = try date("2026-12-11")
        let sunday = try date("2026-12-13")
        let fridayAllowance = WorkdaySpendPacing.allowanceCentsThroughEndOfToday(
            monthlyLimitCents: 40_000,
            cycleStart: cycleStart,
            cycleEnd: cycleEnd,
            now: friday,
            timeZone: calendar.timeZone
        )
        let sundayAllowance = WorkdaySpendPacing.allowanceCentsThroughEndOfToday(
            monthlyLimitCents: 40_000,
            cycleStart: cycleStart,
            cycleEnd: cycleEnd,
            now: sunday,
            timeZone: calendar.timeZone
        )
        XCTAssertEqual(fridayAllowance, sundayAllowance)
    }

    func testChristmasEve2026IsNotAWorkday() throws {
        XCTAssertFalse(WorkdaySpendPacing.isWorkday(try date("2026-12-24"), calendar: calendar))
    }

    private func date(_ text: String) throws -> Date {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return try XCTUnwrap(formatter.date(from: text))
    }
}