import SwiftUI
import SwiftData

struct GymView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \GymDay.created, animation: .default) private var days: [GymDay]
    @AppStorage("gymSeeded") private var seeded = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(days) { day in
                    NavigationLink(value: day) {
                        LabeledContent(day.name) { Text("^[\(day.exercises.count) exercise](inflect: true)") }
                    }
                }
                .onDelete { $0.forEach { context.delete(days[$0]) } }
            }
            .navigationTitle("Gym")
            .navigationDestination(for: GymDay.self) { GymDayView(day: $0) }
            .toolbar {
                Button("Add", systemImage: "plus") { context.insert(GymDay()) }
            }
            .onAppear {
                // First launch: start with your three days.
                guard !seeded else { return }
                seeded = true
                for (i, name) in ["Push", "Pull", "Full-body"].enumerated() {
                    context.insert(GymDay(name: name, created: .now + Double(i)))
                }
            }
        }
    }
}
