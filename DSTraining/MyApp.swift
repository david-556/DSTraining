import SwiftUI
import SwiftData

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Training", systemImage: "calendar") { CalendarView() }
                Tab("Gym", systemImage: "dumbbell") { GymView() }
                Tab("Timers", systemImage: "timer") { TimerListView() }
            }
        }
        .modelContainer(for: [TimerTemplate.self, Session.self, GymDay.self])
    }
}
