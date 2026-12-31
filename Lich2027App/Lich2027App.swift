import SwiftUI

@main
struct Lich2027App: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .onAppear {
                    NotificationScheduler.shared.requestPermission()
                    NotificationScheduler.shared.rescheduleRollingWindow(items: store.items)
                }
        }
    }
}
