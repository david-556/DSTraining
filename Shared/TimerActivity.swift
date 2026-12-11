import ActivityKit
import Foundation

// What the lock screen shows while a timer runs. Used by the app and the widget.
nonisolated struct TimerActivity: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var step: String
        var end: Date        // when the current step ends
        var pausedLeft: Int? // seconds left, if paused
    }
    var name: String
}
