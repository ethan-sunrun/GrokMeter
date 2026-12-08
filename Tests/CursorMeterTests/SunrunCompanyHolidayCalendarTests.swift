import XCTest
@testable import CursorMeter

final class SunrunCompanyHolidayCalendarTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Chicago")!
        return calendar
    }

    func testMartinLutherKingDay2026IsCompanyHoliday() throws {
        let day = try date("2026-01-19")
        XCTAssertTrue(SunrunCompanyHolidayCalendar.isCompanyHoliday(day, calendar: calendar))
    }

    func testRegularTuesday2026IsNotCompanyHoliday() throws {
        let day = try date("2026-01-06")
        XCTAssertFalse(SunrunCompanyHolidayCalendar.isCompanyHoliday(day, calendar: calendar))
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