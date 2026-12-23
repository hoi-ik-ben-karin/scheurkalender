import XCTest
@testable import Scheurkalender

final class CalendarViewModelTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar
    }

    func testBirthdaysMatchMonthAndDay() throws {
        let date = try makeDate(year: 2025, month: 6, day: 6)
        let birthdays = [
            Birthday(id: "bart", name: "Bart", month: 6, day: 6),
            Birthday(id: "ineke", name: "Ineke", month: 6, day: 6),
            Birthday(id: "fred", name: "Fred", month: 1, day: 30)
        ]
        let viewModel = CalendarViewModel(
            calendar: calendar,
            date: date,
            birthdays: birthdays,
            artists: [],
            top40Hits: []
        )

        XCTAssertEqual(viewModel.birthdays(on: date).map(\.name), ["Bart", "Ineke"])
    }

    func testTearOffAndPreviousDayChangeOneDay() throws {
        let date = try makeDate(year: 2025, month: 1, day: 31)
        let viewModel = CalendarViewModel(
            calendar: calendar,
            date: date,
            birthdays: [],
            artists: [],
            top40Hits: []
        )

        viewModel.tearOff()
        XCTAssertEqual(viewModel.selectedDate, try makeDate(year: 2025, month: 2, day: 1))

        viewModel.showPreviousDay()
        XCTAssertEqual(viewModel.selectedDate, date)
    }

    func testTop40HitMatchesExactSaturdayDate() throws {
        let saturday = try makeDate(year: 1980, month: 6, day: 7)
        let sunday = try makeDate(year: 1980, month: 6, day: 8)
        let otherSaturday = try makeDate(year: 1981, month: 6, day: 6)
        let outsideSupportedYears = try makeDate(year: 2024, month: 6, day: 1)
        let hits = [
            try makeHit(id: "first", year: 1980, month: 6, day: 7),
            try makeHit(id: "other-year", year: 1981, month: 6, day: 6),
            try makeHit(id: "sunday", year: 1980, month: 6, day: 8),
            try makeHit(id: "outside", year: 2024, month: 6, day: 1)
        ]
        let viewModel = CalendarViewModel(
            calendar: calendar,
            date: saturday,
            birthdays: [],
            artists: [],
            top40Hits: hits
        )

        XCTAssertEqual(viewModel.top40Hit(on: saturday)?.id, "first")
        XCTAssertEqual(viewModel.top40Hit(on: otherSaturday)?.id, "other-year")
        XCTAssertNil(viewModel.top40Hit(on: sunday))
        XCTAssertNil(viewModel.top40Hit(on: outsideSupportedYears))
    }

    func testSelectedYearChangesCalendarDate() throws {
        let date = try makeDate(year: 2024, month: 6, day: 1)
        let viewModel = CalendarViewModel(
            calendar: calendar,
            date: date,
            birthdays: [],
            artists: [],
            top40Hits: []
        )

        viewModel.selectedYear = 1980

        XCTAssertEqual(viewModel.selectedYear, 1980)
        XCTAssertEqual(viewModel.selectedDate, try makeDate(year: 1980, month: 6, day: 1))
    }

    func testTop40YearsCoverRequestedPeriod() {
        let viewModel = CalendarViewModel(
            calendar: calendar,
            date: Date(),
            birthdays: [],
            artists: [],
            top40Hits: []
        )

        XCTAssertEqual(viewModel.top40Years.first, 1965)
        XCTAssertEqual(viewModel.top40Years.last, 1989)
        XCTAssertEqual(viewModel.top40Years.count, 25)
    }

    private func makeDate(year: Int, month: Int, day: Int) throws -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return try XCTUnwrap(calendar.date(from: components))
    }

    private func makeHit(id: String, year: Int, month: Int, day: Int) throws -> Top40Hit {
        Top40Hit(
            id: id,
            year: year,
            month: month,
            day: day,
            title: "Testnummer",
            artist: "Testartiest",
            sourceURL: try XCTUnwrap(URL(string: "https://example.com/\(id)"))
        )
    }
}
