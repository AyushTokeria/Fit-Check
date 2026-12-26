import CoreGraphics
import Testing
@testable import Fit_Check

struct AvatarLayoutTests {

    private let size = CGSize(width: 126, height: 300)

    private func layout(_ bodyType: BodyType, size: CGSize? = nil) -> AvatarLayout {
        AvatarLayout(size: size ?? self.size, bodyType: bodyType)
    }

    @Test func partsRunTopToBottomInOrder() {
        for bodyType in BodyType.allCases {
            let l = layout(bodyType)
            #expect(l.headCenterY - l.headHeight / 2 >= 0)
            #expect(l.headCenterY + l.headHeight / 2 < l.shoulderY)
            #expect(l.neckTop < l.shoulderY)
            #expect(l.shoulderY < l.waistY)
            #expect(l.waistY < l.hemY)
            #expect(l.hemY < l.hipY)
            #expect(l.hipY < l.footY)
            #expect(l.footY <= l.size.height)
        }
    }

    @Test func everythingFitsInsideTheFrameWidth() {
        for bodyType in BodyType.allCases {
            let l = layout(bodyType)
            #expect(l.centerX + l.shoulderHalf <= l.size.width)
            #expect(l.centerX + l.armJointX + l.armWidth / 2 <= l.size.width)
            #expect(l.centerX + l.hipHalf <= l.size.width)
            #expect(l.centerX - l.armJointX - l.armWidth / 2 >= 0)
            for shape in FaceShape.allCases {
                #expect(l.headWidth(for: shape) < l.size.width)
            }
        }
    }

    @Test func theBodyWidthFollowsTheOutlineAtEachKeyHeight() {
        let l = layout(.fem)
        #expect(l.halfWidth(at: l.shoulderY) == l.shoulderHalf)
        #expect(l.halfWidth(at: l.waistY) == l.waistHalf)
        #expect(l.halfWidth(at: l.hipY) == l.hipHalf)
        #expect(l.halfWidth(at: 0) == l.shoulderHalf)
        #expect(l.halfWidth(at: l.size.height) == l.hipHalf)
    }

    @Test func theWaistIsNarrowerThanTheShouldersAndHipsOnBothBodies() {
        for bodyType in BodyType.allCases {
            let l = layout(bodyType)
            #expect(l.waistHalf < l.shoulderHalf)
            #expect(l.waistHalf < l.hipHalf)
        }
    }

    @Test func theMascBodyHasBroaderShouldersAndTheFemBodyWiderHips() {
        let masc = layout(.masc)
        let fem = layout(.fem)
        #expect(masc.shoulderHalf > fem.shoulderHalf)
        #expect(fem.hipHalf > masc.hipHalf)
        #expect(masc.shoulderHalf / masc.hipHalf > fem.shoulderHalf / fem.hipHalf)
    }

    @Test func halfWidthIsContinuousAlongTheBody() {
        let l = layout(.masc)
        var previous = l.halfWidth(at: l.shoulderY)
        var y = l.shoulderY
        while y < l.hipY {
            y += 1
            let current = l.halfWidth(at: y)
            #expect(abs(current - previous) < 2)
            previous = current
        }
    }

    @Test func facesHaveDistinctWidthsWithLongNarrowestAndRoundWidest() {
        let l = layout(.masc)
        let widths = FaceShape.allCases.map { l.headWidth(for: $0) }
        #expect(Set(widths).count == widths.count)
        #expect(widths.min() == l.headWidth(for: .long))
        #expect(widths.max() == l.headWidth(for: .round))
        #expect(widths.allSatisfy { $0 > 0 && $0 < l.headHeight })
    }

    @Test func theLayoutScalesWithTheFrame() {
        let small = layout(.fem, size: CGSize(width: 63, height: 150))
        let big = layout(.fem, size: CGSize(width: 126, height: 300))
        #expect(abs(big.shoulderY - small.shoulderY * 2) < 0.001)
        #expect(abs(big.hipHalf - small.hipHalf * 2) < 0.001)
        #expect(abs(big.legLength - small.legLength * 2) < 0.001)
        #expect(abs(big.headHeight - small.headHeight * 2) < 0.001)
    }

}

struct AvatarPoseTests {

    @Test func standingHasNoSwingOrBob() {
        let pose = AvatarPose.standing
        #expect(pose.legSwing == 0)
        #expect(pose.armSwing == 0)
        #expect(pose.bob == 0)
    }

    @Test func aWalkStartsAndMidpointsAtRest() {
        for phase in [0.0, 0.5, 1.0] {
            let pose = AvatarPose.walking(phase: phase)
            #expect(abs(pose.legSwing) < 1e-9)
            #expect(abs(pose.armSwing) < 1e-9)
        }
    }

    @Test func swingIsBoundedAndReachesItsLimits() {
        var maxLeg = 0.0
        var maxArm = 0.0
        for step in 0...200 {
            let pose = AvatarPose.walking(phase: Double(step) / 200)
            maxLeg = max(maxLeg, abs(pose.legSwing))
            maxArm = max(maxArm, abs(pose.armSwing))
            #expect(abs(pose.legSwing) <= AvatarPose.legSwingDegrees + 1e-9)
            #expect(abs(pose.armSwing) <= AvatarPose.armSwingDegrees + 1e-9)
        }
        #expect(abs(maxLeg - AvatarPose.legSwingDegrees) < 0.01)
        #expect(abs(maxArm - AvatarPose.armSwingDegrees) < 0.01)
    }

    @Test func armsSwingOppositeToTheLegsOnTheSameSide() {
        for step in 1..<100 where step != 50 {
            let pose = AvatarPose.walking(phase: Double(step) / 100)
            #expect(pose.legSwing * pose.armSwing < 0)
        }
    }

    @Test func aWalkCycleRepeatsEveryWholePhase() {
        for phase in [0.1, 0.3, 0.77] {
            let a = AvatarPose.walking(phase: phase)
            let b = AvatarPose.walking(phase: phase + 1)
            #expect(abs(a.legSwing - b.legSwing) < 1e-9)
            #expect(abs(a.armSwing - b.armSwing) < 1e-9)
        }
    }

    @Test func theBodyBobsTwiceAsOftenAsTheLegsSwingAndNeverBelowRest() {
        let quarter = AvatarPose.walking(phase: 0.25)
        let threeQuarter = AvatarPose.walking(phase: 0.75)
        #expect(abs(quarter.bob - 1) < 1e-9)
        #expect(abs(threeQuarter.bob - 1) < 1e-9)
        for step in 0...100 {
            let bob = AvatarPose.walking(phase: Double(step) / 100).bob
            #expect(bob >= 0 && bob <= 1)
        }
    }

}
