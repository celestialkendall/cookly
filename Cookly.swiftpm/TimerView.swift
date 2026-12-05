import SwiftUI
import AudioToolbox

struct TimerRequest: Identifiable {
    let id = UUID()
    let minutes: Int
    let label: String
}

/// Countdown timer that opens from a recipe step.
struct TimerView: View {
    @Environment(\.dismiss) private var dismiss
    let request: TimerRequest

    @State private var remaining: TimeInterval
    @State private var endDate: Date? = nil
    @State private var finished = false
    private let tick = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    init(request: TimerRequest) {
        self.request = request
        _remaining = State(initialValue: TimeInterval(request.minutes * 60))
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(request.label)
                .font(.headline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top)

            Text(finished ? "Time's up!" : format(remaining))
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(finished ? Theme.accent : Color.primary)

            HStack(spacing: 16) {
                Button {
                    reset()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(Theme.chip, in: Capsule())
                }
                Button {
                    if endDate == nil { start() } else { pause() }
                } label: {
                    Label(endDate == nil ? "Start" : "Pause", systemImage: endDate == nil ? "play.fill" : "pause.fill")
                        .foregroundStyle(.black)
                        .padding(.horizontal, 24).padding(.vertical, 10)
                        .background(Theme.accent, in: Capsule())
                }
                .disabled(finished)
                Button {
                    addMinute()
                } label: {
                    Label("+1 min", systemImage: "plus")
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(Theme.chip, in: Capsule())
                }
            }
            .font(.subheadline.bold())
            .buttonStyle(.plain)

            Button("Close") { dismiss() }
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .onAppear { start() }
        .onReceive(tick) { _ in
            guard let endDate else { return }
            remaining = max(0, endDate.timeIntervalSinceNow)
            if remaining <= 0 {
                self.endDate = nil
                finished = true
                Log.info("Timer finished: \(request.minutes) min")
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                AudioServicesPlaySystemSound(1005)
            }
        }
    }

    private func start() {
        guard remaining > 0 else { return }
        endDate = Date().addingTimeInterval(remaining)
        Log.info("Timer running: \(Int(remaining)) seconds left")
    }

    private func pause() {
        Log.info("Timer paused")
        if let endDate { remaining = max(0, endDate.timeIntervalSinceNow) }
        endDate = nil
    }

    private func reset() {
        endDate = nil
        finished = false
        remaining = TimeInterval(request.minutes * 60)
    }

    private func addMinute() {
        finished = false
        if let endDate {
            self.endDate = endDate.addingTimeInterval(60)
        } else {
            remaining += 60
        }
    }

    private func format(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded(.up))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
