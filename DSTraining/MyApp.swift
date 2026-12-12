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
            .submitLabel(.done)                   // return key says "done" and closes the keyboard
            .scrollDismissesKeyboard(.interactively) // swipe down closes it too
        }
        .modelContainer(for: [TimerTemplate.self, Session.self, GymDay.self])
    }
}

extension View {
    // "Done" above number pads, which have no return key. Shown only while one is open.
    func numberPadDone(_ show: Bool) -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if show {
                    Spacer()
                    Button("Done") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
        }
    }
}
