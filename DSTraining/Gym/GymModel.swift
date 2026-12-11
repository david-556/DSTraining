import Foundation
import SwiftData

nonisolated struct Exercise: Codable, Hashable, Identifiable {
    var id = UUID()
    var name = "New exercise"
    var sets = 3
    var reps = "8-12"
    var prKg = 0.0
    var prReps = 0
    var prDate: Date?

    var plan: String { "\(sets) × \(reps)" }
    var pr: String? {
        guard prKg > 0 else { return nil }
        let date = prDate.map { " · " + $0.formatted(.dateTime.day().month(.abbreviated)) } ?? ""
        return "\(prKg.formatted()) kg × \(prReps)" + date
    }
}

// A training day like "Push", with its exercise plan.
@Model final class GymDay {
    var name = "New day"
    var created = Date() // keeps days in the order they were added
    var exercises: [Exercise] = []

    init(name: String = "New day", created: Date = .now) {
        self.name = name
        self.created = created
    }
}
