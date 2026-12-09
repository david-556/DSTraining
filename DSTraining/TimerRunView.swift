import SwiftUI
import AudioToolbox
import UserNotifications

struct TimerRunView: View {
    let steps: [Step]
    @Environment(\.dismiss) private var dismiss
    @State private var start = Date()
    @State private var pausedAt: Date?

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
                .font(.title2)
                .labelStyle(.iconOnly)
                .buttonStyle(.bordered)
                .buttonBorderShape(.circle)
            }
            .onChange(of: i) { AudioServicesPlayAlertSound(1005) } // sound + vibration
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            scheduleAlerts()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        }
    }

    private func togglePause() {
        if let pausedAt {
            start += Date().timeIntervalSince(pausedAt)
            self.pausedAt = nil
        } else {
            pausedAt = Date()
        }
        scheduleAlerts()
    }

    // Notifications ring at each step end while the phone is locked.
    private func scheduleAlerts() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard pausedAt == nil else { return }
        let t = elapsed(Date())
        for (i, end) in ends.enumerated() where Double(end) > t {
            let content = UNMutableNotificationContent()
            content.title = i + 1 < steps.count ? steps[i + 1].name : "Done"
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: Double(end) - t, repeats: false)
            center.add(UNNotificationRequest(identifier: "step\(i)", content: content, trigger: trigger))
        }
    }
}
