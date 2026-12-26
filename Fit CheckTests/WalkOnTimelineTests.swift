import Testing
@testable import Fit_Check

struct WalkOnTimelineTests {

    private let samples = stride(from: 0.0, through: WalkOnTimeline.walkDuration, by: 0.05).map { $0 }

    @Test func theAvatarStartsSmallAndFarAndEndsFullSizeAtItsFinalPlace() {
        let start = WalkOnTimeline.frame(at: 0)
        #expect(start.progress == 0)
        #expect(start.scale == WalkOnTimeline.startScale)
        #expect(start.rise == WalkOnTimeline.startRise)
        let end = WalkOnTimeline.frame(at: WalkOnTimeline.walkDuration)
        #expect(end.progress == 1)
        #expect(end.scale == 1)
        #expect(end.rise == 0)
    }

    @Test func theAvatarGrowsAndComesDownTheScreenSteadily() {
        var previous = WalkOnTimeline.frame(at: 0)
        for time in samples.dropFirst() {
            let frame = WalkOnTimeline.frame(at: time)
            #expect(frame.scale >= previous.scale)
            #expect(frame.rise <= previous.rise)
            #expect(frame.scale <= 1 && frame.scale >= WalkOnTimeline.startScale)
            previous = frame
        }
    }

    @Test func theAvatarWalksUntilItArrivesAndThenStandsStill() {
        let during = WalkOnTimeline.frame(at: 2)
        if case .walking = during.pose {} else { Issue.record("expected a walking pose") }
        #expect(WalkOnTimeline.frame(at: WalkOnTimeline.walkDuration).pose == .standing)
        #expect(WalkOnTimeline.frame(at: WalkOnTimeline.totalDuration).pose == .standing)
    }

    @Test func theLegsAreAtRestAtTheStartAndJustBeforeArriving() {
        #expect(abs(WalkOnTimeline.frame(at: 0).pose.legSwing) < 1e-9)
        let almost = WalkOnTimeline.frame(at: WalkOnTimeline.walkDuration - 0.001)
        #expect(abs(almost.pose.legSwing) < 0.5)
    }

    @Test func theWalkTakesWholeStepsSoItEndsOnARestingPose() {
        #expect(WalkOnTimeline.cycles == WalkOnTimeline.cycles.rounded())
        let atEnd = AvatarPose.walking(phase: WalkOnTimeline.cycles)
        #expect(abs(atEnd.legSwing) < 1e-9)
    }

    @Test func theTimelineIsClampedOutsideTheWalk() {
        #expect(WalkOnTimeline.frame(at: -5) == WalkOnTimeline.frame(at: 0))
        #expect(WalkOnTimeline.frame(at: 100) == WalkOnTimeline.frame(at: WalkOnTimeline.walkDuration))
    }

    @Test func itFinishesAfterTheWalkAndAShortHold() {
        #expect(WalkOnTimeline.totalDuration > WalkOnTimeline.walkDuration)
        #expect(!WalkOnTimeline.isFinished(at: WalkOnTimeline.walkDuration))
        #expect(!WalkOnTimeline.isFinished(at: WalkOnTimeline.totalDuration - 0.01))
        #expect(WalkOnTimeline.isFinished(at: WalkOnTimeline.totalDuration))
    }

    @Test func theWalkIsAboutFourSeconds() {
        #expect(WalkOnTimeline.walkDuration == 4)
    }

}

struct AppTabTests {

    @Test func homeIsTheFirstTabThenWardrobeOutfitsAndSettings() {
        #expect(AppTab.allCases == [.home, .wardrobe, .outfits, .settings])
    }

}
