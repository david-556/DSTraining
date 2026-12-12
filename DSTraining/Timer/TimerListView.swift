import SwiftUI
import SwiftData

struct TimerListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TimerTemplate.name, animation: .default) private var timers: [TimerTemplate]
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
                                .font(.system(size: 40))
                                .frame(width: 56, height: 56)
                                .buttonStyle(.borderless) // tap only the button, not the row
                                .disabled(timer.steps.isEmpty)
                        }
                    }
                }
                .onDelete { $0.forEach { context.delete(timers[$0]) } }
            }
            .navigationTitle("Timers")
            .navigationDestination(for: TimerTemplate.self) { TimerEditView(timer: $0) }
            .fullScreenCover(item: $running) { TimerRunView(timer: $0) }
            .toolbar {
                Button("Add", systemImage: "plus") { context.insert(TimerTemplate()) }
            }
        }
    }
}

#Preview {
    TimerListView().modelContainer(for: TimerTemplate.self, inMemory: true)
}
