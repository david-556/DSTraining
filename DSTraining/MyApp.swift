import SwiftUI
import SwiftData
import UserNotifications

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task { _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) }
        }
        .modelContainer(for: TimerTemplate.self)
    }
}
