import XCTest

final class TrialTests: XCTestCase {
    private let threeDays = Duration.seconds(259_200)

    func testJumpInChangeCountOnlyShowsTheValueActuallyRead() {
        var trial = Trial()
        trial.start(revision: 10)
        trial.didLeave()
        trial.sample(revision: { 13 }) { ["gamma"] }
        trial.finish()
        XCTAssertEqual(trial.readings, [.gamma])
        XCTAssertFalse(trial.complete)
    }

    func testNotesLineEndingsAndURLSpellingStillMatchInOrder() {
        var trial = Trial()
        trial.start(revision: 0)
        trial.didLeave()
        trial.sample(revision: { 1 }) { ["alpha\n"] }
        trial.sample(revision: { 2 }) { ["https://example.org/"] }
        trial.sample(revision: { 3 }) { ["gamma"] }
        trial.finish()
        XCTAssertTrue(trial.complete)
        XCTAssertEqual(trial.readings, [.alpha, .link, .gamma])
    }

    func testExpiredTrialNeverReadsUnrelatedClipboardContents() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: { 1 }, now: { start + .seconds(119) }) { ["alpha"] }
        trial.sample(revision: { 2 }, now: { start + .seconds(120) }) {
            XCTFail("Attempted to read after expiry")
            return nil
        }
        trial.finish()
        XCTAssertEqual(trial.phase, .expired)
        XCTAssertEqual(trial.readings, [.alpha])
    }

    func testReadsOnlyNewRevisionsWhileAwayAndResetsBetweenTrials() {
        var trial = Trial()
        let unexpected: () -> [String]? = {
            XCTFail("Unnecessary clipboard read")
            return nil
        }
        trial.sample(revision: { 1 }, read: unexpected)
        trial.start(revision: 4)
        trial.sample(revision: { 5 }, read: unexpected)
        trial.didLeave()
        trial.sample(revision: { 4 }, read: unexpected)
        trial.sample(revision: { 5 }) { ["gamma"] }
        trial.sample(revision: { 5 }, read: unexpected)
        trial.finish()
        trial.sample(revision: { 6 }, read: unexpected)
        XCTAssertEqual(trial.readings, [.gamma])
        trial.start(revision: 6)
        XCTAssertTrue(trial.readings.isEmpty)
    }

    func testOneBatchAndUnknownOrUnavailableValuesCannotFillTheHistory() {
        var trial = Trial()
        trial.start(revision: 0)
        trial.didLeave()
        trial.sample(revision: { 1 }) { ["alpha", "https://example.org", "gamma"] }
        trial.sample(revision: { 2 }) { ["https://example.org/private"] }
        trial.sample(revision: { 3 }) { nil }
        XCTAssertEqual(trial.readings, [])
        trial.sample(revision: { 3 }) { ["gamma"] }
        trial.finish()
        XCTAssertEqual(trial.readings, [.gamma])
        XCTAssertFalse(trial.complete)
    }

    func testWrongOrderIsNotACompleteRun() {
        var trial = Trial()
        trial.start(revision: 0)
        trial.didLeave()
        trial.sample(revision: { 1 }) { ["gamma"] }
        trial.sample(revision: { 2 }) { ["alpha"] }
        trial.sample(revision: { 3 }) { ["https://example.org"] }
        trial.finish()
        XCTAssertFalse(trial.complete)
    }

    func testWaitingOnInstructionsAlsoExpiresAndOldTimerCannotEndNewTrial() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        let firstDeadline = start + .seconds(120)
        trial.start(revision: 1, at: start + .seconds(20))
        trial.expireIfNeeded(at: firstDeadline)
        XCTAssertEqual(trial.phase, .ready)
        trial.expireIfNeeded(at: start + .seconds(140))
        XCTAssertEqual(trial.phase, .expired)
        trial.didLeave()
        XCTAssertEqual(trial.phase, .expired)
    }

    func testEachCopyExpiresThreeDaysAfterLastObservationOfPreviousRevision() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: { 0 }, now: { start + .seconds(10) }) { nil }
        trial.sample(revision: { 1 }, now: { start + .seconds(20) }) { ["alpha"] }
        trial.sample(revision: { 1 }, now: { start + .seconds(40) }) { nil }
        trial.sample(revision: { 2 }, now: { start + .seconds(70) }) { ["gamma"] }
        trial.finish()

        let firstExpiry = start + .seconds(10) + threeDays
        trial.expireIfNeeded(at: firstExpiry - .nanoseconds(1))
        XCTAssertEqual(trial.readings, [.alpha, .gamma])
        trial.expireIfNeeded(at: firstExpiry)
        XCTAssertEqual(trial.readings, [.gamma])
        trial.expireIfNeeded(at: firstExpiry + .seconds(30))
        XCTAssertTrue(trial.readings.isEmpty)
    }

    func testExpiredExtraReadingCannotTurnAnIncorrectSequenceIntoSuccess() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: { 1 }, now: { start + .seconds(1) }) { ["gamma"] }
        trial.sample(revision: { 2 }, now: { start + .seconds(2) }) { ["alpha"] }
        trial.sample(revision: { 3 }, now: { start + .seconds(3) }) { ["https://example.org"] }
        trial.sample(revision: { 4 }, now: { start + .seconds(4) }) { ["gamma"] }
        trial.finish()
        XCTAssertFalse(trial.complete)
        trial.expireIfNeeded(at: start + threeDays)
        XCTAssertFalse(trial.complete)
    }

    func testResumeAfterSuspensionDiscardsOverdueReadingsBeforeDisplay() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: { 1 }, now: { start + .seconds(5) }) { ["alpha"] }
        trial.sample(revision: { 2 }, now: { start + .seconds(10) }) { ["gamma"] }
        XCTAssertEqual(trial.nextDeadline, start + .seconds(120))
        trial.finish()
        XCTAssertEqual(trial.nextDeadline, start + threeDays)

        let resume = start + threeDays + .seconds(2)
        XCTAssertTrue(trial.isOverdue(at: resume))
        trial.expireIfNeeded(at: resume)
        XCTAssertFalse(trial.isOverdue(at: resume))
        XCTAssertEqual(trial.readings, [.gamma])
        XCTAssertEqual(trial.expiredCount, 1)
        XCTAssertEqual(trial.nextDeadline, start + .seconds(5) + threeDays)
        trial.expireIfNeeded(at: start + threeDays + .seconds(10))
        XCTAssertTrue(trial.readings.isEmpty)
        XCTAssertNil(trial.nextDeadline)
    }

    func testWaitingForPastePermissionDoesNotExtendRetention() {
        let start = ContinuousClock.now
        var now = start
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: { 1 }, now: { now }) {
            now += .seconds(15)
            return ["alpha"]
        }
        trial.sample(revision: { 2 }, now: { now + .seconds(5) }) { ["alpha"] }
        trial.finish()
        XCTAssertEqual(trial.nextDeadline, start + threeDays)
        trial.expireIfNeeded(at: start + threeDays)
        XCTAssertEqual(trial.entries.map(\.position), [2])
        XCTAssertEqual(trial.nextDeadline, start + .seconds(15) + threeDays)
    }

    func testReadFinishingAfterCaptureWindowCannotStartRetention() {
        var now = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: now)
        trial.didLeave()
        trial.sample(revision: { 1 }, now: { now }) {
            now += .seconds(121)
            return ["gamma"]
        }
        trial.finish()
        XCTAssertTrue(trial.readings.isEmpty)
        XCTAssertEqual(trial.phase, .expired)
        XCTAssertNil(trial.nextDeadline)
    }

    func testRemainingDuplicatesKeepTheirOriginalPositions() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: { 1 }, now: { start + .seconds(1) }) { ["alpha"] }
        trial.sample(revision: { 2 }, now: { start + .seconds(2) }) { ["gamma"] }
        trial.sample(revision: { 3 }, now: { start + .seconds(3) }) { ["gamma"] }
        trial.finish()
        let firstExpiry = start + threeDays
        trial.expireIfNeeded(at: firstExpiry)
        XCTAssertEqual(trial.entries.map(\.position), [2, 3])
        trial.expireIfNeeded(at: firstExpiry + .seconds(1))
        XCTAssertEqual(trial.entries.map(\.position), [3])
        trial.start(revision: 3, at: firstExpiry + .seconds(2))
        XCTAssertTrue(trial.entries.isEmpty)
        XCTAssertEqual(trial.expiredCount, 0)
    }

    func testDuplicateCopiesAreSeparateButRepeatedNotificationsAreNot() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: { 1 }, now: { start + .seconds(1) }) { ["alpha"] }
        trial.sample(revision: { 1 }, now: { start + .seconds(2) }) {
            XCTFail("Already captured this change")
            return nil
        }
        trial.sample(revision: { 2 }, now: { start + .seconds(3) }) { ["alpha"] }
        trial.finish()
        XCTAssertEqual(trial.readings, [.alpha, .alpha])
        XCTAssertEqual(trial.entries.map(\.position), [1, 2])
        XCTAssertFalse(trial.complete)
    }

    func testRetryAfterUnavailableReadPreservesFirstChangeWindow() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: { 1 }, now: { start + .seconds(15) }) { nil }
        trial.sample(revision: { 1 }, now: { start + .seconds(30) }) { ["https://example.org"] }
        trial.sample(revision: { 2 }, now: { start + .seconds(60) }) { ["https://example.org"] }
        trial.finish()
        XCTAssertEqual(trial.readings, [.link, .link])
        XCTAssertEqual(trial.nextDeadline, start + threeDays)
        trial.expireIfNeeded(at: start + threeDays)
        XCTAssertEqual(trial.entries.map(\.position), [2])
        XCTAssertEqual(trial.nextDeadline, start + .seconds(30) + threeDays)
    }

    func testChangeDuringReadCannotCountOneCopyAsTwo() {
        var trial = Trial()
        trial.start(revision: 0)
        trial.didLeave()
        var revision = 1
        trial.sample(revision: { revision }) {
            revision = 2
            return ["gamma"]
        }
        trial.sample(revision: { revision }) { ["gamma"] }
        trial.finish()
        XCTAssertEqual(trial.readings, [.gamma])
    }
}
