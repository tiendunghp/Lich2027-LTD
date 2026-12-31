import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedTab = 0
    @State private var selectedDate = Date()

    var body: some View {
        ZStack {
            themeBackground
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                BlocCalendarView(selectedDate: $selectedDate)
                    .tabItem {
                        Label("Tờ Lịch", systemImage: "calendar.day.timeline.left")
                    }
                    .tag(0)

                MonthLookupView(selectedDate: $selectedDate)
                    .tabItem {
                        Label("Lịch Tháng", systemImage: "calendar")
                    }
                    .tag(1)

                TasksAndGioView()
                    .tabItem {
                        Label("Công Việc", systemImage: "checklist")
                    }
                    .tag(2)

                SettingsView()
                    .tabItem {
                        Label("Tùy Chọn", systemImage: "gearshape.fill")
                    }
                    .tag(3)
            }
            .tint(accentColor)
        }
        .preferredColorScheme(store.theme.isDark ? .dark : .light)
    }

    @ViewBuilder
    private var themeBackground: some View {
        switch store.theme {
        case .glass:
            ZStack {
                if let data = store.customAlbumImageData, let img = UIImage(data: data) {
                    Image(uiImage: img).resizable().scaledToFill().blur(radius: 24).overlay(Color.black.opacity(0.45))
                } else {
                    LinearGradient(colors: [Color(red: 0.08, green: 0.11, blue: 0.18), Color(red: 0.14, green: 0.18, blue: 0.28)], startPoint: .top, endPoint: .bottom)
                }
            }
        case .darkRoom:
            Color(red: 0.05, green: 0.03, blue: 0.03)
        case .light:
            Color(UIColor.systemGroupedBackground)
        case .dark:
            Color(red: 0.06, green: 0.06, blue: 0.07)
        case .giayDo:
            Color(red: 0.96, green: 0.94, blue: 0.89)
        }
    }

    private var accentColor: Color {
        store.theme == .darkRoom
            ? Color(red: 0.9, green: 0.66, blue: 0.36)
            : Color(red: 0.78, green: 0.16, blue: 0.16)
    }
}
