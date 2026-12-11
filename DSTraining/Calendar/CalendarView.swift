import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query(sort: \Session.date) private var sessions: [Session]
    @State private var month = Date()
    @State private var openDay: Date? // tapped day → popup
    private let cal = Calendar.current

    var body: some View {
        NavigationStack {
            List {
                Section { monthGrid }
                    .listRowInsets(EdgeInsets(top: 8, leading: 4, bottom: 8, trailing: 4)) // more width for days
            }
            .navigationTitle("Training")
            .sheet(item: $openDay) { DayView(day: $0) }
        }
    }

    private var monthGrid: some View {
        VStack {
            HStack {
                monthButton("Previous", "chevron.left", -1)
                Spacer()
                Text(month, format: .dateTime.month(.wide).year()).font(.title2.bold())
                Spacer()
                monthButton("Next", "chevron.right", 1)
            }
            .padding(.horizontal, 4)

            Grid {
                GridRow { ForEach(weekdays.indices, id: \.self) { Text(weekdays[$0]).foregroundStyle(.secondary) } }
                ForEach(Array(stride(from: 0, to: days.count, by: 7)), id: \.self) { week in
                    GridRow {
                        ForEach(week..<min(week + 7, days.count), id: \.self) { i in
                            if let day = days[i] { dayCell(day) } else { Color.clear }
                        }
                    }
                }
            }
        }
    }

    // Day number with the names of that day's sessions (max 2, then "+1").
    private func dayCell(_ day: Date) -> some View {
        let titles = sessions(on: day).map(\.title)
        return Button { openDay = day } label: {
            VStack(spacing: 2) {
                Text(day, format: .dateTime.day()).font(.title3)
                VStack(spacing: 0) {
                    ForEach(titles.prefix(2).indices, id: \.self) { Text(titles[$0]) }
                    if titles.count > 2 { Text("+\(titles.count - 2)") }
                }
                .font(.system(size: 11, weight: .medium))
                // A single name of several words may wrap ("neck / stretching");
                // a single long word shrinks instead of breaking ("Basketbal / l").
                .lineLimit(titles.count == 1 && titles[0].contains(" ") ? 2 : 1)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(titles.count == 1 ? 0.6 : 1) // several names: same size, cut with "…"
                .foregroundStyle(.tint)
                .frame(height: 30, alignment: .top)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(cal.isDateInToday(day) ? Color.accentColor.opacity(0.35) : .clear, in: .rect(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private func sessions(on day: Date) -> [Session] {
        sessions.filter { cal.isDate($0.date, inSameDayAs: day) }
    }

    // Month arrow with a full 44×44 tap area.
    private func monthButton(_ label: String, _ icon: String, _ by: Int) -> some View {
        Button { month = cal.date(byAdding: .month, value: by, to: month)! } label: {
            Image(systemName: icon).font(.title2).frame(width: 44, height: 44).contentShape(.rect)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(label)
    }

    // Days of the shown month, with empty slots before day 1 so weekdays line up.
    private var days: [Date?] {
        let first = cal.dateInterval(of: .month, for: month)!.start
        let count = cal.range(of: .day, in: .month, for: month)!.count
        let blanks = (cal.component(.weekday, from: first) - cal.firstWeekday + 7) % 7
        return Array(repeating: nil, count: blanks) + (0..<count).map { cal.date(byAdding: .day, value: $0, to: first) }
    }

    private var weekdays: [String] {
        let s = cal.veryShortStandaloneWeekdaySymbols, f = cal.firstWeekday - 1
        return Array(s[f...] + s[..<f])
    }
}

extension Date: @retroactive Identifiable { public var id: Date { self } } // lets .sheet(item:) take a Date

#Preview {
    CalendarView().modelContainer(for: Session.self, inMemory: true)
}
