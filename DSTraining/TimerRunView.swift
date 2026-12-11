import SwiftUI
import SwiftData
import AVFoundation
import ActivityKit

struct TimerRunView: View {
    let timer: TimerTemplate
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var start = Date()
    @State private var pausedAt: Date?
    @State private var chimes: [AVAudioPlayer] = []
    @State private var activity: Activity<TimerActivity>? // lock-screen countdown
    @State private var updates: Task<Void, Never>?

    private var steps: [Step] { timer.steps }

    // Second at which each step ends, e.g. [30, 60, 75].
    private var ends: [Int] { steps.indices.map { i in steps[...i].reduce(0) { $0 + $1.seconds } } }

    private func elapsed(_ now: Date) -> Double { (pausedAt ?? now).timeIntervalSince(start) }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.2)) { context in
            let t = elapsed(context.date)
            let i = ends.firstIndex { t < Double($0) } ?? steps.count

            VStack(spacing: 32) {
                if i < steps.count {
                    Text(steps[i].name).font(.title)
                    Text(format(Int((Double(ends[i]) - t).rounded(.up))))
                        .font(.system(size: 96, weight: .light).monospacedDigit())
                    Text(i + 1 < steps.count ? "Next: \(steps[i + 1].name)" : "Last step")
                        .foregroundStyle(.secondary)
                } else {
                    Text("Done").font(.largeTitle)
                }

                HStack(spacing: 40) {
                    Button("Stop", systemImage: "xmark") { dismiss() }
                    if i < steps.count {
                        Button(pausedAt == nil ? "Pause" : "Resume",
                               systemImage: pausedAt == nil ? "pause.fill" : "play.fill", action: togglePause)
                    }
                }
                .font(.largeTitle)
                .controlSize(.extraLarge)
                .labelStyle(.iconOnly)
                .buttonStyle(.bordered)
                .buttonBorderShape(.circle)
            }
            .sensoryFeedback(.success, trigger: i) // vibration at each step end
            .onChange(of: i) { _, step in
                // Finished to the end (not stopped) → log it in the calendar.
                if step == steps.count {
                    modelContext.insert(Session(date: start, sport: .timer, name: timer.name, seconds: timer.total))
                }
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            // .playback keeps sounding when locked or on silent; music keeps playing.
            try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
            try? AVAudioSession.sharedInstance().setActive(true)
            activity = try? Activity.request(attributes: .init(name: timer.name), content: .init(state: state, staleDate: nil))
            scheduleChimes()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            chimes.forEach { $0.stop() }
            updates?.cancel()
            Task { [activity] in await activity?.end(nil, dismissalPolicy: .immediate) }
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    private func togglePause() {
        if let pausedAt {
            start += Date().timeIntervalSince(pausedAt)
            self.pausedAt = nil
        } else {
            pausedAt = Date()
        }
        scheduleChimes()
    }

    // Queue one chime per remaining step end; the audio system plays them even when locked.
    private func scheduleChimes() {
        chimes.forEach { $0.stop() }
        chimes = []
        updates?.cancel()
        Task { [activity, state] in await activity?.update(.init(state: state, staleDate: nil)) }
        guard pausedAt == nil, let url = Bundle.main.url(forResource: "chime", withExtension: "caf") else { return }
        let t = elapsed(Date())
        for end in ends where Double(end) > t {
            guard let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.play(atTime: player.deviceCurrentTime + Double(end) - t)
            chimes.append(player)
        }
        // Update the lock screen at each step end (the app keeps running thanks to the audio).
        updates = Task {
            for end in ends where Double(end) > t {
                await activity?.update(.init(state: state, staleDate: nil))
                try? await Task.sleep(for: .seconds(Double(end) - elapsed(Date()) + 0.1))
                if Task.isCancelled { return }
            }
            await activity?.end(nil, dismissalPolicy: .immediate)
        }
    }

    // Current step for the lock screen.
    private var state: TimerActivity.ContentState {
        let t = elapsed(Date())
        let i = min(ends.firstIndex { t < Double($0) } ?? steps.count - 1, steps.count - 1)
        let left = Double(ends[i]) - t
        return .init(step: steps[i].name, end: Date() + left, pausedLeft: pausedAt == nil ? nil : Int(left.rounded(.up)))
    }
}
