import SwiftUI

@main
struct SiShiApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
        }
    }
}

struct ContentView: View {
    @State private var currentDate: Date = Calendar.current.startOfDay(for: Date())
    @State private var navigationTrigger = UUID()
    @State private var showDatePickerSheet = false
    @State private var showWeather = false
    @State private var tempPickedDate: Date = Date()

    var body: some View {
        ZStack {
            SiShiTheme.paperBase.ignoresSafeArea()

            BookPageCurlView(
                currentDate: $currentDate,
                navigationTrigger: $navigationTrigger,
                onSelectDateTap: {
                    tempPickedDate = currentDate
                    showDatePickerSheet = true
                },
                onReturnTodayTap: {
                    currentDate = Calendar.current.startOfDay(for: Date())
                    navigationTrigger = UUID()
                }
            )
            // The page controller must reach the physical bottom edge;
            // its SwiftUI page keeps the date and menu inside the safe area.
            .ignoresSafeArea(edges: .bottom)
        }
        .onOpenURL { url in
            guard url.scheme == "sishi" else { return }
            if url.host == "weather" {
                showDatePickerSheet = false
                showWeather = true
            } else if url.host == "calendar" {
                showWeather = false
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("sishi.openWeather"))) { _ in
            showWeather = true
        }
        .fullScreenCover(isPresented: $showWeather) {
            WeatherDetailView()
        }
        .sheet(isPresented: $showDatePickerSheet) {
            NavigationStack {
                VStack(spacing: 16) {
                    DatePicker("择日翻阅", selection: $tempPickedDate, displayedComponents: [.date])
                        .datePickerStyle(.graphical)
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                        .tint(SiShiTheme.inkPrimary)
                        .padding(.horizontal)
                    Spacer()
                }
                .padding(.top, 12)
                .background(SiShiTheme.paperBase.ignoresSafeArea())
                .navigationTitle("择日翻阅")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("取消") { showDatePickerSheet = false }
                            .foregroundStyle(SiShiTheme.inkSecondary)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("翻至此日") {
                            currentDate = Calendar.current.startOfDay(for: tempPickedDate)
                            navigationTrigger = UUID()
                            showDatePickerSheet = false
                        }
                        .foregroundStyle(SiShiTheme.inkPrimary)
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}
