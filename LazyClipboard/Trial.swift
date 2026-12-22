import Foundation

struct Trial {
    enum Marker: String, CaseIterable {
        case alpha = "alpha"
        case link = "https://example.org"
        case gamma = "gamma"
    }

    enum Phase {
        case idle, ready, measuring, finished, expired
    }

    struct Reading {
        let position: Int
        let marker: Marker
        let expiresAt: ContinuousClock.Instant
    }

    private(set) var entries: [Reading] = []
    private(set) var expiredCount = 0
    private(set) var phase: Phase = .idle
    private var captureDeadline = ContinuousClock.now
    private var lastRevision = 0
    private var lastCheckedAt = ContinuousClock.now
    private var pendingCopySince: ContinuousClock.Instant?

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

    var complete: Bool {
        expiredCount == 0 && readings == Marker.allCases
    }

    mutating func start(revision: Int, at now: ContinuousClock.Instant = .now) {
        self = Trial()
        captureDeadline = now + .seconds(120)
        lastRevision = revision
        lastCheckedAt = now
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
        revision: () -> Int,
        now: () -> ContinuousClock.Instant = { .now },
        read: () -> [String]?
    ) {
        let checkedAt = now()
        expireIfNeeded(at: checkedAt)
        guard phase == .measuring else { return }
        let currentRevision = revision()
        if currentRevision != lastRevision {
            // UIKit omits the write time, so use the earliest possible instant for this change.
            pendingCopySince = lastCheckedAt
            lastRevision = currentRevision
        }
        lastCheckedAt = checkedAt
        guard let pendingCopySince else { return }
        let items = read()
        let verifiedAt = now()
        expireIfNeeded(at: verifiedAt)
        guard phase == .measuring, revision() == currentRevision else { return }
        lastCheckedAt = verifiedAt
        guard let items, items.count == 1 else { return }
        self.pendingCopySince = nil
        let text = items[0].trimmingCharacters(in: .whitespacesAndNewlines)
        let marker = text == Marker.link.rawValue + "/" ? Marker.link : Marker(rawValue: text)
        if let marker {
            entries.append(Reading(
                position: entries.count + 1,
                marker: marker,
                expiresAt: pendingCopySince + .seconds(72 * 60 * 60)
            ))
        }
    }

    mutating func finish() {
        if phase == .measuring {
            phase = .finished
        }
    }
}
