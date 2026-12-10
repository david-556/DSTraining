import SwiftUI
import AVFoundation

struct TimerRunView: View {
    let steps: [Step]
    @Environment(\.dismiss) private var dismiss
    @State private var start = Date()
    @State private var pausedAt: Date?
    @State private var chimes: [AVAudioPlayer] = []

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
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            // .playback keeps sounding when locked or on silent; music keeps playing.
            try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
            try? AVAudioSession.sharedInstance().setActive(true)
            scheduleChimes()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            chimes.forEach { $0.stop() }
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
        guard pausedAt == nil, let url = Bundle.main.url(forResource: "chime", withExtension: "caf") else { return }
        let t = elapsed(Date())
        for end in ends where Double(end) > t {
            guard let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.play(atTime: player.deviceCurrentTime + Double(end) - t)
            chimes.append(player)
        }
    }
}
