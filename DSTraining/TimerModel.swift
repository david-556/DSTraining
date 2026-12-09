import Foundation
import SwiftData

nonisolated struct Step: Codable, Hashable, Identifiable {
    var id = UUID()
    var name = "Stretch"
    var seconds = 30
}

@Model final class TimerTemplate {
    var name = "New Timer"
    var steps = [Step()]
    init() {}

    var total: Int { steps.reduce(0) { $0 + $1.seconds } }
}

func format(_ seconds: Int) -> String {
    String(format: "%d:%02d", seconds / 60, seconds % 60)
}
