import Combine
import Foundation

final class CalendarViewModel: ObservableObject {
    @Published var selectedDate: Date
    @Published private(set) var familyBirthdays: [Birthday] = []
    @Published private(set) var artistBirthdays: [ArtistBirthday] = []
    @Published private(set) var top40Hits: [Top40Hit] = []
    @Published private(set) var loadingError: String?

    let top40Years = Array(1965...1989)
    private let calendar: Calendar

    var selectedYear: Int {
        get { calendar.component(.year, from: selectedDate) }
        set {
            var components = calendar.dateComponents(
                [.era, .year, .month, .day, .hour, .minute, .second, .nanosecond],
                from: selectedDate
            )
            components.year = newValue
            guard let updatedDate = calendar.date(from: components) else { return }
            selectedDate = updatedDate
        }
    }

    var calendarYears: [Int] {
        let currentYear = calendar.component(.year, from: Date())
        return Array(min(1965, selectedYear)...max(1989, max(currentYear, selectedYear)))
    }

    init(calendar: Calendar = .current, date: Date = Date(), bundle: Bundle = .main) {
        self.calendar = calendar
        selectedDate = calendar.startOfDay(for: date)

        do {
            familyBirthdays = try ContentLoader.load("birthdays", from: bundle)
            artistBirthdays = try ContentLoader.load("artists", from: bundle)
            top40Hits = try ContentLoader.load("top40hits", from: bundle)
        } catch {
            loadingError = error.localizedDescription
        }
    }

    init(calendar: Calendar, date: Date, birthdays: [Birthday], artists: [ArtistBirthday], top40Hits: [Top40Hit]) {
        self.calendar = calendar
        selectedDate = calendar.startOfDay(for: date)
        familyBirthdays = birthdays
        artistBirthdays = artists
        self.top40Hits = top40Hits
    }

    func tearOff() {
        guard let nextDate = calendar.date(byAdding: .day, value: 1, to: selectedDate) else { return }
        selectedDate = nextDate
    }

    func showPreviousDay() {
        guard let previousDate = calendar.date(byAdding: .day, value: -1, to: selectedDate) else { return }
        selectedDate = previousDate
    }

    func showToday() {
        selectedDate = calendar.startOfDay(for: Date())
    }

    func birthdays(on date: Date) -> [Birthday] {
        let components = calendar.dateComponents([.month, .day], from: date)
        return familyBirthdays.filter { $0.month == components.month && $0.day == components.day }
    }

    func artists(on date: Date) -> [ArtistBirthday] {
        let components = calendar.dateComponents([.month, .day], from: date)
        return artistBirthdays.filter { $0.month == components.month && $0.day == components.day }
    }

    func isSaturday(_ date: Date) -> Bool {
        calendar.component(.weekday, from: date) == 7
    }

    func top40Hit(on date: Date) -> Top40Hit? {
        guard isSaturday(date) else { return nil }
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = components.year, let month = components.month, let day = components.day,
              top40Years.contains(year) else { return nil }
        return top40Hits.first {
            $0.year == year && $0.month == month && $0.day == day
        }
    }

    func date(for hit: Top40Hit) -> Date? {
        var components = DateComponents()
        components.year = hit.year
        components.month = hit.month
        components.day = hit.day
        return calendar.date(from: components)
    }

    func dateTitle(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "nl_NL")
        formatter.dateFormat = "EEEE d MMMM yyyy"
        return formatter.string(from: date)
    }
}

private enum ContentLoader {
    static func load<T: Decodable>(_ resource: String, from bundle: Bundle) throws -> T {
        guard let url = bundle.url(forResource: resource, withExtension: "json") else {
            throw ContentLoaderError.missingResource(resource)
        }
        return try JSONDecoder().decode(T.self, from: Data(contentsOf: url))
    }
}

private enum ContentLoaderError: LocalizedError {
    case missingResource(String)

    var errorDescription: String? {
        switch self {
        case .missingResource(let resource):
            return "Het gegevensbestand \(resource).json ontbreekt."
        }
    }
}
