import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = CalendarViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    DayPageView(viewModel: viewModel)
                        .padding()
                        .id(viewModel.selectedDate)
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            )
                        )
                        .animation(.easeInOut(duration: 0.25), value: viewModel.selectedDate)
                }

                HStack(spacing: 12) {
                    Button {
                        withAnimation {
                            viewModel.showPreviousDay()
                        }
                    } label: {
                        Label("Vorige", systemImage: "chevron.left")
                    }
                    .buttonStyle(.bordered)

                    Spacer()

                    Button {
                        withAnimation {
                            viewModel.tearOff()
                        }
                    } label: {
                        Label("Scheur af", systemImage: "arrow.right")
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
            }
            .navigationTitle("Scheurkalender")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Vandaag") {
                        withAnimation {
                            viewModel.showToday()
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
