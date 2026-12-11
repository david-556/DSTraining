import ActivityKit
import WidgetKit
import SwiftUI

// Lock screen and Dynamic Island while a timer runs.
struct TimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerActivity.self) { context in
            HStack {
                VStack(alignment: .leading) {
                    Text(context.attributes.name).font(.subheadline).foregroundStyle(.secondary)
                    Text(context.state.step).font(.title2)
                }
                Spacer()
                countdown(context.state)
                    .font(.system(size: 44, weight: .light).monospacedDigit())
                    .multilineTextAlignment(.trailing) // timer text fills the width; keep digits on the right
            }
            .padding()
            .activityBackgroundTint(.black)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Text(context.state.step).font(.title3) }
                DynamicIslandExpandedRegion(.trailing) { countdown(context.state).font(.title3.monospacedDigit()) }
            } compactLeading: {
                Image(systemName: "timer")
            } compactTrailing: {
                countdown(context.state).monospacedDigit().multilineTextAlignment(.trailing).frame(width: 44)
            } minimal: {
                Image(systemName: "timer")
            }
        }
    }

    // Counts down by itself; when paused shows the frozen time.
    private func countdown(_ state: TimerActivity.ContentState) -> Text {
        if let left = state.pausedLeft { return Text(String(format: "%d:%02d", left / 60, left % 60)) }
        return Text(timerInterval: Date.now...max(state.end, .now), countsDown: true)
    }
}
