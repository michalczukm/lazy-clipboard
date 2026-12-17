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

    private struct Reading {
        let marker: Marker
        let expiresAt: ContinuousClock.Instant
    }

    private var entries: [Reading] = []
    private(set) var expiredCount = 0
    private(set) var phase: Phase = .idle
    private var captureDeadline = ContinuousClock.now
    private var lastRevision = 0

    var isRunning: Bool {
        phase == .ready || phase == .measuring
    }

    var nextDeadline: ContinuousClock.Instant? {
        isRunning ? captureDeadline : entries.first?.expiresAt
    }

    func isOverdue(at now: ContinuousClock.Instant = .now) -> Bool {
        guard let nextDeadline else { return false }
        return now >= nextDeadline
    }

    var readings: [Marker] {
        entries.map(\.marker)
    }

    func positions(of marker: Marker) -> [Int] {
        entries.enumerated().compactMap { index, entry in
            entry.marker == marker ? expiredCount + index + 1 : nil
        }
    }

    var complete: Bool {
        expiredCount == 0 && readings == Marker.allCases
    }

    mutating func start(revision: Int, at now: ContinuousClock.Instant = .now) {
        self = Trial()
        captureDeadline = now + .seconds(120)
        lastRevision = revision
        phase = .ready
    }

    mutating func didLeave() {
        if phase == .ready {
            phase = .measuring
        }
    }

    mutating func expireIfNeeded(at now: ContinuousClock.Instant = .now) {
        guard isOverdue(at: now) else { return }
        let previousCount = entries.count
        entries.removeAll { $0.expiresAt <= now }
        expiredCount += previousCount - entries.count
        if isRunning {
            phase = .expired
        }
    }

    mutating func sample(
        revision: Int,
        now: () -> ContinuousClock.Instant = { .now },
        read: () -> [String]?
    ) {
        expireIfNeeded(at: now())
        guard phase == .measuring, revision != lastRevision else { return }
        let items = read()
        let readAt = now()
        expireIfNeeded(at: readAt)
        guard phase == .measuring, let items, items.count == 1 else { return }
        lastRevision = revision
        let text = items[0].trimmingCharacters(in: .whitespacesAndNewlines)
        let marker = text == Marker.link.rawValue + "/" ? Marker.link : Marker(rawValue: text)
        if let marker {
            entries.append(Reading(marker: marker, expiresAt: readAt + .seconds(72 * 60 * 60)))
        }
    }

    mutating func finish() {
        if phase == .measuring {
            phase = .finished
        }
    }
}
