import SwiftUI
import SwiftData

// One training day: its exercises with plan (sets × reps) and PR.
struct GymDayView: View {
    @Bindable var day: GymDay
    @Environment(\.modelContext) private var context
    @State private var logged = false

    var body: some View {
        List {
            TextField("Name", text: $day.name).font(.headline)

            Section("Exercises") {
                ForEach($day.exercises) { $exercise in
                    NavigationLink { ExerciseEditView(exercise: $exercise) } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(exercise.name)
                                Text(exercise.plan).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if let pr = exercise.pr { Text("PR \(pr)").foregroundStyle(.tint) }
                        }
                    }
                }
                .onDelete { day.exercises.remove(atOffsets: $0) }
                .onMove { day.exercises.move(fromOffsets: $0, toOffset: $1) }

                Button("Add Exercise", systemImage: "plus") { withAnimation { day.exercises.append(Exercise()) } }
            }
        }
        .toolbar {
            EditButton()
            // Puts just the day's name (e.g. "Push") into today's calendar.
            Button(logged ? "Logged" : "Log workout", systemImage: logged ? "checkmark" : "calendar.badge.plus") {
                context.insert(Session(date: .now, sport: .gym, name: day.name))
                logged = true
            }
            .disabled(logged)
        }
    }
}

struct ExerciseEditView: View {
    @Binding var exercise: Exercise
    @FocusState private var onNumber: Bool? // a number field is being edited

    var body: some View {
        Form {
            TextField("Name", text: $exercise.name).font(.headline)

            Section("Plan") {
                Stepper("Sets: \(exercise.sets)", value: $exercise.sets, in: 1...10)
                LabeledContent("Reps") {
                    TextField("8-12", text: $exercise.reps).multilineTextAlignment(.trailing)
                }
            }

            Section("PR") {
                LabeledContent("Weight") {
                    HStack {
                        TextField("0", value: blankBinding($exercise.prKg), format: .number).keyboardType(.decimalPad)
                            .focused($onNumber, equals: true)
                        Text("kg")
                    }
                }
                LabeledContent("Reps") {
                    TextField("0", value: blankBinding($exercise.prReps), format: .number).keyboardType(.numberPad)
                        .focused($onNumber, equals: true)
                }
                if exercise.prKg > 0 {
                    DatePicker("Date", selection: Binding { exercise.prDate ?? .now } set: { exercise.prDate = $0 },
                               displayedComponents: .date)
                }
            }
            .multilineTextAlignment(.trailing)
        }
        .numberPadDone(onNumber == true)
        // New PR typed in → remember when.
        .onChange(of: [exercise.prKg, Double(exercise.prReps)]) { exercise.prDate = .now }
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
