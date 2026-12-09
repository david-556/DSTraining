import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TimerTemplate.name) private var timers: [TimerTemplate]

    var body: some View {
        NavigationStack {
            List {
                ForEach(timers) { timer in
                    NavigationLink(value: timer) {
                        LabeledContent(timer.name, value: format(timer.total))
                    }
                }
                .onDelete { $0.forEach { context.delete(timers[$0]) } }
            }
            .navigationTitle("Timers")
            .navigationDestination(for: TimerTemplate.self) { TimerEditView(timer: $0) }
            .toolbar {
                Button("Add", systemImage: "plus") { context.insert(TimerTemplate()) }
            }
        }
    }
}

#Preview {
    ContentView().modelContainer(for: TimerTemplate.self, inMemory: true)
}
