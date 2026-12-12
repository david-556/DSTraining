import SwiftUI

struct SessionEditView: View {
    @Bindable var session: Session
    @Environment(\.dismiss) private var dismiss
    @FocusState private var onNumber: Bool? // a number field is being edited

    var body: some View {
        NavigationStack {
            Form {
                if session.sport == .timer {
                    LabeledContent("Timer", value: session.name)
                } else {
                    Picker("Sport", selection: $session.sport) {
                        ForEach([Sport.run, .bike, .gym, .other], id: \.self) { Image(systemName: $0.icon) }
                    }
                    .pickerStyle(.segmented)
                    TextField("Name (e.g. Tennis)", text: $session.name)
                }

                DatePicker("Date", selection: $session.date)

                LabeledContent("Time") {
                    HStack {
                        TextField("0", value: minutes, format: .number).frame(width: 50).focused($onNumber, equals: true)
                        Text("min")
                        TextField("0", value: secs, format: .number).frame(width: 40).focused($onNumber, equals: true)
                        Text("sec")
                    }
                }
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)

                if session.hasDistance {
                    LabeledContent("Distance") {
                        HStack {
                            TextField("0", value: km, format: .number).focused($onNumber, equals: true)
                            Text("km")
                        }
                    }
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    if let pace = session.pace { LabeledContent("Pace", value: pace) }
                }

                TextField("Notes", text: $session.notes, axis: .vertical)
            }
            .toolbar { Button("Done") { dismiss() } }
            .numberPadDone(onNumber == true)
        }
    }

    // Time is stored in seconds; edit it as minutes + seconds.
    private var minutes: Binding<Int?> {
        blankBinding(Binding { session.seconds / 60 } set: { session.seconds = $0 * 60 + session.seconds % 60 })
    }
    private var secs: Binding<Int?> {
        blankBinding(Binding { session.seconds % 60 } set: { session.seconds = session.seconds / 60 * 60 + $0 })
    }
    private var km: Binding<Double?> { blankBinding($session.km) }
}

// Number field binding where 0 shows as an empty field, so typing doesn't land next to a "0".
func blankBinding<T: Numeric>(_ value: Binding<T>) -> Binding<T?> {
    Binding { value.wrappedValue == 0 ? nil : value.wrappedValue } set: { value.wrappedValue = $0 ?? 0 }
}
