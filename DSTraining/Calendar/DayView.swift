import SwiftUI
import SwiftData

// Popup with all activities of one day.
struct DayView: View {
    let day: Date
    @Environment(\.modelContext) private var context
    @Query(sort: \Session.date, animation: .default) private var all: [Session]
    @State private var editing: Session?

    private var sessions: [Session] { all.filter { Calendar.current.isDate($0.date, inSameDayAs: day) } }

    var body: some View {
        NavigationStack {
            List {
                ForEach(sessions) { session in
                    Button { editing = session } label: { row(session) }
                }
                .onDelete { $0.forEach { context.delete(sessions[$0]) } }
            }
            .overlay { if sessions.isEmpty { ContentUnavailableView("No activities", systemImage: "calendar") } }
            .navigationTitle(day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Add", systemImage: "plus") {
                    let session = Session(date: day)
                    context.insert(session)
                    editing = session
                }
            }
            .sheet(item: $editing) { SessionEditView(session: $0) }
        }
        .presentationDetents([.medium, .large])
    }

    private func row(_ session: Session) -> some View {
        Label {
            LabeledContent(session.title, value: [session.distance,
                                                  session.seconds > 0 ? format(session.seconds) : nil, session.pace]
                .compactMap { $0 }.joined(separator: " · "))
        } icon: {
            Image(systemName: session.sport.icon)
        }
    }
}
