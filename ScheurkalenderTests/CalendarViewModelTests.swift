import Foundation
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

    func testTop40NoChartEntryMatchesExactSaturday() throws {
        let date = try makeDate(year: 1974, month: 12, day: 28)
        let entry = Top40Hit(
            id: "top40-1974-12-28",
            year: 1974,
            month: 12,
            day: 28,
            title: nil,
            artist: nil,
            sourceURL: try XCTUnwrap(URL(string: "https://example.com/no-chart")),
            kind: .noChart,
            note: "Er verscheen geen Top 40 in deze week."
        )
        let viewModel = CalendarViewModel(
            calendar: calendar,
            date: date,
            birthdays: [],
            artists: [],
            top40Hits: [entry]
        )

        XCTAssertEqual(viewModel.top40Hit(on: date)?.kind, .noChart)
        XCTAssertNil(viewModel.top40Hit(on: date)?.title)
        XCTAssertNil(viewModel.top40Hit(on: try makeDate(year: 1974, month: 12, day: 29)))
    }

    func testTop40EntryKindsDecode() throws {
        let decoder = JSONDecoder()
        let hit = try decoder.decode(Top40Hit.self, from: Data("""
        {
          "id": "top40-1965-01-02",
          "year": 1965,
          "month": 1,
          "day": 2,
          "kind": "number-one",
          "title": "I feel fine",
          "artist": "The Beatles",
          "sourceURL": "https://www.top40.nl/top40/1965/week-1"
        }
        """.utf8))
        let noChart = try decoder.decode(Top40Hit.self, from: Data("""
        {
          "id": "top40-1974-12-28",
          "year": 1974,
          "month": 12,
          "day": 28,
          "kind": "no-chart",
          "note": "Er verscheen geen Top 40 in deze week.",
          "sourceURL": "https://example.com/no-chart"
        }
        """.utf8))

        XCTAssertEqual(hit.kind, .numberOne)
        XCTAssertEqual(hit.title, "I feel fine")
        XCTAssertEqual(noChart.kind, .noChart)
        XCTAssertNil(noChart.title)
        XCTAssertEqual(noChart.note, "Er verscheen geen Top 40 in deze week.")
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
