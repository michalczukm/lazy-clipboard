import Combine
import SwiftUI
import UIKit

@main
struct LazyClipboardApp: App {
    var body: some Scene {
        WindowGroup {
            TrialView()
        }
    }
}

private struct TrialView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var trial = Trial()
    @State private var dark = false

    private var theme: LazyTheme { LazyTheme(dark: dark) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack {
                    (Text("lazy clipboard") + Text(".").foregroundColor(theme.accent))
                        .font(LazyTheme.bold)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button {
                        dark.toggle()
                    } label: {
                        Image(systemName: dark ? "sun.max" : "moon")
                            .font(.title2)
                            .frame(width: 48, height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(dark ? "Switch to light mode" : "Switch to dark mode")
                }
                if scenePhase == .active, !trial.isOverdue() {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(message.title)
                            .font(LazyTheme.heading)
                            .accessibilityAddTraits(.isHeader)
                        Text(message.instructions)
                            .foregroundStyle(theme.muted)
                            .lineSpacing(3)
                    }
                    if trial.phase != .finished || !trial.entries.isEmpty {
                        VStack(spacing: 0) {
                            if trial.phase == .finished {
                                ForEach(trial.entries, id: \.position) { entry in
                                    separator
                                    markerRow(entry.position, entry.marker)
                                }
                            } else {
                                ForEach(Array(Trial.Marker.allCases.enumerated()), id: \.offset) { index, marker in
                                    separator
                                    markerRow(index + 1, marker)
                                }
                            }
                            separator
                        }
                    }
                    controls
                    Label("You have 2 minutes to finish the trial. The app keeps each entry only in RAM for up to 72 hours after you copy it. iOS doesn’t report the exact copy time, so entries may expire up to 2 minutes early. Starting a new trial clears the results.", systemImage: "lock")
                        .font(LazyTheme.caption)
                        .foregroundStyle(theme.muted)
                        .lineSpacing(2)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .font(LazyTheme.body)
        .foregroundStyle(theme.ink)
        .background(theme.paper)
        .preferredColorScheme(dark ? .dark : .light)
        .task(id: trial.nextDeadline) {
            guard let deadline = trial.nextDeadline else { return }
            do {
                try await Task.sleep(until: deadline, clock: .continuous)
            } catch {
                return
            }
            trial.expireIfNeeded()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                trial.didLeave()
            } else if phase == .active {
                trial.expireIfNeeded()
                if trial.phase == .measuring {
                    sampleClipboard()
                    trial.finish()
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)) { _ in
            sampleClipboard()
        }
    }

    private func sampleClipboard() {
        guard trial.phase == .measuring else { return }
        let board = UIPasteboard.general
        trial.sample(revision: { board.changeCount }) {
            guard board.numberOfItems == 1 else { return nil }
            if board.hasURLs, let urls = board.urls, !urls.isEmpty {
                return urls.map(\.absoluteString)
            }
            return board.hasStrings ? board.strings : nil
        }
    }

    private var separator: some View {
        Rectangle().fill(theme.line).frame(height: 1)
    }

    private func markerRow(_ number: Int, _ marker: Trial.Marker) -> some View {
        HStack(spacing: 12) {
            Image(systemName: marker == .link ? "link" : "text.alignleft")
                .foregroundStyle(theme.accent)
                .frame(width: 24)
                .accessibilityHidden(true)
            Text(verbatim: marker.rawValue)
                .font(LazyTheme.semibold)
            Spacer(minLength: 0)
            if trial.phase == .finished {
                Label("Copy \(number)", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(theme.accent)
            } else {
                Text("\(number)").foregroundStyle(theme.muted)
            }
        }
        .font(LazyTheme.caption)
        .monospacedDigit()
        .frame(minHeight: 64)
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var message: (title: String, instructions: String) {
        switch trial.phase {
        case .idle:
            return (
                "Test three copies",
                "In Notes, put each value below on its own line. Then come back here and start the trial."
            )
        case .ready, .measuring:
            return (
                "Switch to Notes",
                "Wait about 30 seconds in Notes. Copy the lines one at a time, in order. Return here after the third copy. If iOS asks, allow pasting from Notes."
            )
        case .expired:
            return (
                "Trial timed out",
                "Start a new trial and return to the app within 2 minutes."
            )
        case .finished where trial.expiredCount > 0:
            if trial.readings.isEmpty {
                return ("Results expired", "All entries have expired. You can repeat the trial.")
            }
            return ("Some entries expired", "The remaining copies keep their original numbers.")
        case .finished where trial.complete:
            return (
                "All three copies matched",
                "The app read all three lines in order. It may still miss copies in future trials."
            )
        case .finished where trial.readings.isEmpty:
            return (
                "No copies recognized",
                "Check that you allowed pasting from Notes and copied each test line separately."
            )
        case .finished:
            return ("Trial results", "These are all the copies the app recognized, including duplicates. The count or order differs from the test sequence.")
        }
    }

    private var controls: some View {
        Button {
            if trial.isRunning {
                trial = Trial()
            } else {
                let start = ContinuousClock.now
                trial.start(revision: UIPasteboard.general.changeCount, at: start)
            }
        } label: {
            Text(trial.isRunning ? "Cancel trial" : (trial.phase == .idle ? "Start trial" : "Repeat trial"))
                .font(LazyTheme.semibold)
                .foregroundStyle(theme.onAction)
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(theme.action, in: RoundedRectangle(cornerRadius: 10))
        }
    }
}
