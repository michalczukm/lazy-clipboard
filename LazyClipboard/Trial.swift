import Foundation

struct Trial {
    enum Marker: String, CaseIterable {
        case alpha = "alfa"
        case link = "https://example.org"
        case gamma = "gamma"
    }

    enum Phase {
        case idle, ready, measuring, finished, expired
    }

    private(set) var phase: Phase = .idle
    private(set) var readings: [Marker] = []
    private(set) var deadline = ContinuousClock.now
    private var lastRevision = 0

    var complete: Bool {
        readings == Marker.allCases
    }

    mutating func start(revision: Int, at now: ContinuousClock.Instant = .now) {
        self = Trial()
        deadline = now + .seconds(120)
        lastRevision = revision
        phase = .ready
    }

    mutating func didLeave() {
        if phase == .ready {
            phase = .measuring
        }
    }

    mutating func expireIfNeeded(at now: ContinuousClock.Instant = .now) {
        if (phase == .ready || phase == .measuring) && now >= deadline {
            phase = .expired
        }
    }

    mutating func sample(
        revision: Int,
        at now: ContinuousClock.Instant = .now,
        read: () -> [String]?
    ) {
        expireIfNeeded(at: now)
        guard phase == .measuring, revision != lastRevision,
              let items = read(), items.count == 1 else { return }
        lastRevision = revision
        let text = items[0].trimmingCharacters(in: .whitespacesAndNewlines)
        if text == Marker.link.rawValue + "/" {
            readings.append(.link)
        } else if let marker = Marker(rawValue: text) {
            readings.append(marker)
        }
    }

    mutating func finish() {
        if phase == .measuring {
            phase = .finished
        }
    }
}
