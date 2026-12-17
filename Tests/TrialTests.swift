import XCTest

final class TrialTests: XCTestCase {
    func testJumpInChangeCountOnlyShowsTheValueActuallyRead() {
        var trial = Trial()
        trial.start(revision: 10)
        trial.didLeave()
        trial.sample(revision: 13) { ["gamma"] }
        trial.finish()
        XCTAssertEqual(trial.readings, [.gamma])
        XCTAssertFalse(trial.complete)
    }

    func testNotesLineEndingsAndURLSpellingStillMatchInOrder() {
        var trial = Trial()
        trial.start(revision: 0)
        trial.didLeave()
        trial.sample(revision: 1) { ["alfa\n"] }
        trial.sample(revision: 2) { ["https://example.org/"] }
        trial.sample(revision: 3) { ["gamma"] }
        trial.finish()
        XCTAssertTrue(trial.complete)
        XCTAssertEqual(trial.readings, [.alpha, .link, .gamma])
    }

    func testExpiredTrialNeverReadsUnrelatedClipboardContents() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        trial.didLeave()
        trial.sample(revision: 1, at: start + .seconds(119)) { ["alfa"] }
        trial.sample(revision: 2, at: start + .seconds(120)) {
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
        trial.sample(revision: 1, read: unexpected)
        trial.start(revision: 4)
        trial.sample(revision: 5, read: unexpected)
        trial.didLeave()
        trial.sample(revision: 4, read: unexpected)
        trial.sample(revision: 5) { ["gamma"] }
        trial.sample(revision: 5, read: unexpected)
        trial.finish()
        trial.sample(revision: 6, read: unexpected)
        XCTAssertEqual(trial.readings, [.gamma])
        trial.start(revision: 6)
        XCTAssertTrue(trial.readings.isEmpty)
    }

    func testOneBatchAndUnknownOrUnavailableValuesCannotFillTheHistory() {
        var trial = Trial()
        trial.start(revision: 0)
        trial.didLeave()
        trial.sample(revision: 1) { ["alfa", "https://example.org", "gamma"] }
        trial.sample(revision: 2) { ["https://example.org/private"] }
        trial.sample(revision: 3) { nil }
        XCTAssertEqual(trial.readings, [])
        trial.sample(revision: 3) { ["gamma"] }
        trial.finish()
        XCTAssertEqual(trial.readings, [.gamma])
        XCTAssertFalse(trial.complete)
    }

    func testWrongOrderIsNotACompleteRun() {
        var trial = Trial()
        trial.start(revision: 0)
        trial.didLeave()
        trial.sample(revision: 1) { ["gamma"] }
        trial.sample(revision: 2) { ["alfa"] }
        trial.sample(revision: 3) { ["https://example.org"] }
        trial.finish()
        XCTAssertFalse(trial.complete)
    }

    func testWaitingOnInstructionsAlsoExpiresAndOldTimerCannotEndNewTrial() {
        let start = ContinuousClock.now
        var trial = Trial()
        trial.start(revision: 0, at: start)
        let firstDeadline = trial.deadline
        trial.start(revision: 1, at: start + .seconds(20))
        trial.expireIfNeeded(at: firstDeadline)
        XCTAssertEqual(trial.phase, .ready)
        trial.expireIfNeeded(at: start + .seconds(140))
        XCTAssertEqual(trial.phase, .expired)
        trial.didLeave()
        XCTAssertEqual(trial.phase, .expired)
    }
}
