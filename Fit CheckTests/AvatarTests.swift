import RealityKit
import simd
import Testing
@testable import Fit_Check

@MainActor
struct AvatarTests {
    @Test func referenceHeightIsUnscaled() {
        #expect(AvatarHeight(metres: AvatarHeight.reference).scale == 1)
    }

    @Test(arguments: [(0.5, 1.20), (1.55, 1.55), (3.0, 2.10), (Double.nan, 1.70)])
    func heightStaysInRange(input: Double, expected: Double) {
        #expect(AvatarHeight(metres: input).metres == expected)
    }

    @Test func standingPoseIsMirrored() {
        let pose = AvatarPose.standing()
        let left = pose.rotation(for: "leftUpperArm").vector
        let right = pose.rotation(for: "rightUpperArm").vector
        #expect(abs(left.x - right.x) < 0.0001)
        #expect(abs(left.z + right.z) < 0.0001)
        #expect(left.z != 0)
    }

    @Test(arguments: AvatarPiece.allCases)
    func everyPieceHasTheFullSkeleton(piece: AvatarPiece) async throws {
        let figure = try await AvatarFigure(pieces: [piece])
        let posed = Set(AvatarPose.standing().rotations.keys)
        for joints in figure.jointNames {
            #expect(joints.count == 17)
            #expect(posed.isSubset(of: joints))
        }
    }

    @Test func heightKeepsProportions() async throws {
        let figure = try await AvatarFigure()
        figure.apply(AvatarHeight(metres: 2.04))
        let scale = figure.root.scale
        #expect(abs(scale.y - 1.2) < 0.0001)
        #expect(scale.x == scale.y && scale.y == scale.z)
    }

    @Test func dressedAvatarMatchesReferenceHeight() async throws {
        let bounds = try await AvatarFigure().root.visualBounds(relativeTo: nil)
        #expect(abs(bounds.max.y - 1.73) < 0.08)
        #expect(abs(bounds.min.y) < 0.05)
    }
}
