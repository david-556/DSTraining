import SwiftUI

struct TimerEditView: View {
    @Bindable var timer: TimerTemplate
    @State private var running = false

    var body: some View {
        List {
            TextField("Name", text: $timer.name).font(.headline)

            Section("Length: \(format(timer.total))") {
                ForEach($timer.steps) { $step in
                    HStack {
                        TextField("Name", text: $step.name)
                        Stepper(format(step.seconds), value: $step.seconds, in: 5...3600, step: 5)
                            .fixedSize()
                    }
                }
                .onDelete { timer.steps.remove(atOffsets: $0) }
                .onMove { timer.steps.move(fromOffsets: $0, toOffset: $1) }

                // New step copies the last one, so 30+30+30 is just three taps.
                Button("Add Step", systemImage: "plus") {
                    var step = timer.steps.last ?? Step()
                    step.id = UUID()
                    withAnimation { timer.steps.append(step) }
                }
            }
        }
        .toolbar {
            EditButton()
            Button("Start", systemImage: "play.fill") { running = true }
                .disabled(timer.steps.isEmpty)
        }
        .fullScreenCover(isPresented: $running) { TimerRunView(timer: timer) }
    }
}
