import Foundation
import SwiftData

nonisolated enum Sport: String, Codable, CaseIterable {
    case run, bike, gym, other
    case timer = "stretch" // old "stretch" sessions load as timer sessions

    var icon: String {
        switch self {
        case .run: "figure.run"
        case .bike: "figure.outdoor.cycle"
        case .gym: "dumbbell.fill"
        case .other: "figure.mixed.cardio"
        case .timer: "timer"
        }
    }
}

@Model final class Session {
    var date = Date()
    var sport = Sport.run
    var name = "" // own name, e.g. "Push", "Tennis" or a timer's name
    var seconds = 0
    var km = 0.0
    var notes = ""

    init(date: Date, sport: Sport = .run, name: String = "", seconds: Int = 0) {
        self.date = date
        self.sport = sport
        self.name = name
        self.seconds = seconds
    }

    var title: String { name.isEmpty ? sport.rawValue.capitalized : name }

    var hasDistance: Bool { sport == .run || sport == .bike }
    var distance: String? { km > 0 ? "\(km.formatted()) km" : nil }

    // "5:30 /km" for runs, "24.0 km/h" for rides.
    var pace: String? {
        guard km > 0, seconds > 0 else { return nil }
        return sport == .bike
            ? String(format: "%.1f km/h", km / Double(seconds) * 3600)
            : format(Int(Double(seconds) / km)) + " /km"
    }
}
