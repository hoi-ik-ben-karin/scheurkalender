import SwiftUI

struct DayPageView: View {
    @ObservedObject var viewModel: CalendarViewModel

    private var birthdays: [Birthday] {
        viewModel.birthdays(on: viewModel.selectedDate)
    }

    private var artists: [ArtistBirthday] {
        viewModel.artists(on: viewModel.selectedDate)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(viewModel.dateTitle(for: viewModel.selectedDate))
                .font(.title.bold())
                .frame(maxWidth: .infinity, alignment: .leading)

            CalendarYearPicker(viewModel: viewModel)

            if let loadingError = viewModel.loadingError {
                Text(loadingError)
                    .foregroundStyle(.red)
            }

            if birthdays.isEmpty && artists.isEmpty {
                emptyState
            } else {
                birthdayContent
            }

            if viewModel.isSaturday(viewModel.selectedDate) {
                Top40Section(viewModel: viewModel)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(.systemBackground))
        )
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
    }

    private var birthdayContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !birthdays.isEmpty {
                Text("Verjaardagen")
                    .font(.headline)

                ForEach(birthdays) { birthday in
                    Label("\(birthday.name) is jarig!", systemImage: "gift.fill")
                        .font(.title3)
                }
            }

            if !artists.isEmpty {
                Text("Artiesten")
                    .font(.headline)

                ForEach(artists) { artist in
                    ArtistCardView(artist: artist)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "calendar")
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text("Geen verjaardag vandaag")
                .font(.headline)

            Text("Er zijn nog geen verjaardagen of artiesten voor deze dag toegevoegd.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }
}

private struct ArtistCardView: View {
    let artist: ArtistBirthday

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: artist.imageURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Image(systemName: "photo")
                        .font(.largeTitle)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 220)
            .frame(maxWidth: .infinity)
            .background(Color.gray.opacity(0.15))
            .clipped()
            .cornerRadius(12)

            Text(artist.name)
                .font(.title3.bold())

            Link("Foto: \(artist.imageCredit) · \(artist.imageLicense)", destination: artist.imageSourceURL)
                .font(.caption)

            Link("Bron geboortedatum", destination: artist.sourceURL)
                .font(.caption)
        }
    }
}

private struct CalendarYearPicker: View {
    @ObservedObject var viewModel: CalendarViewModel

    var body: some View {
        Picker(
            "Kalenderjaar",
            selection: Binding(
                get: { viewModel.selectedYear },
                set: { viewModel.selectedYear = $0 }
            )
        ) {
            ForEach(viewModel.calendarYears, id: \.self) { year in
                Text(String(year)).tag(year)
            }
        }
        .pickerStyle(.menu)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct Top40Section: View {
    @ObservedObject var viewModel: CalendarViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Top 40 op zaterdag", systemImage: "music.note")
                .font(.headline)

            if !viewModel.top40Years.contains(viewModel.selectedYear) {
                Text("Top 40-gegevens zijn beschikbaar van 1965 tot en met 1989.")
                    .foregroundStyle(.secondary)
            } else if let hit = viewModel.top40Hit(on: viewModel.selectedDate) {
                if hit.kind == .noChart {
                    Text("Geen Top 40 verschenen")
                        .font(.title3.bold())

                    Text(hit.note ?? "Er verscheen geen Top 40 in deze week.")
                        .foregroundStyle(.secondary)

                    Link("Bron van de week", destination: hit.sourceURL)
                        .font(.caption)
                } else if let title = hit.title, let artist = hit.artist {
                    Text(title)
                        .font(.title3.bold())

                    Text(artist)

                    if let date = viewModel.date(for: hit) {
                        Text("Nummer 1 op \(viewModel.dateTitle(for: date))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Link("Bron van de hitnotering", destination: hit.sourceURL)
                        .font(.caption)
                } else {
                    Text("De Top 40-gegevens voor deze datum zijn onvolledig.")
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("Nog geen geverifieerde Top 40-gegevens voor deze datum in \(viewModel.selectedYear).")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }
}
