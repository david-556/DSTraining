import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TimerTemplate.name) private var timers: [TimerTemplate]
    @State private var running: TimerTemplate?

    var body: some View {
        NavigationStack {
            List {
                ForEach(timers) { timer in
                    NavigationLink(value: timer) {
                        HStack {
                            LabeledContent(timer.name, value: format(timer.total))
                            Button("Start", systemImage: "play.circle.fill") { running = timer }
                                .labelStyle(.iconOnly)
                                .font(.title)
                                .frame(width: 44, height: 44) // Apple's minimum tap size
                                .buttonStyle(.borderless) // tap only the button, not the row
                                .disabled(timer.steps.isEmpty)
                        }
                    }
                }
                .onDelete { $0.forEach { context.delete(timers[$0]) } }
            }
            .navigationTitle("Timers")
            .navigationDestination(for: TimerTemplate.self) { TimerEditView(timer: $0) }
            .fullScreenCover(item: $running) { TimerRunView(steps: $0.steps) }
            .toolbar {
                Button("Add", systemImage: "plus") { context.insert(TimerTemplate()) }
            }
        }
    }
}

#Preview {
    ContentView().modelContainer(for: TimerTemplate.self, inMemory: true)
}
