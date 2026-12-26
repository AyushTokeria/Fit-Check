import RealityKit
import simd
import Testing
@testable import Fit_Check

@MainActor
struct AvatarFigureTests {
    @Test func referenceHeightIsUnscaled() {
        #expect(AvatarHeight.scale(cm: AvatarHeight.referenceCm) == 1)
        #expect(AvatarHeight.scale(cm: .nan) == 1)
    }

    @Test func heightStaysInTheAppsRange() {
        #expect(AvatarHeight.scale(cm: 10) == AvatarHeight.scale(cm: AvatarHeight.rangeCm.lowerBound))
        #expect(AvatarHeight.scale(cm: 900) == AvatarHeight.scale(cm: AvatarHeight.rangeCm.upperBound))
        #expect(AvatarHeight.scale(cm: 160) < AvatarHeight.scale(cm: 180))
    }

    @Test func standingPoseIsMirrored() {
        let pose = FigurePose.standing
        let left = pose.rotation(for: "leftUpperArm").vector
        let right = pose.rotation(for: "rightUpperArm").vector
        #expect(abs(left.x - right.x) < 0.0001)
        #expect(abs(left.z + right.z) < 0.0001)
        #expect(left.z != 0)
    }

    @Test(arguments: AvatarPiece.allCases)
    func everyPieceHasTheFullSkeleton(piece: AvatarPiece) async throws {
        let figure = try await AvatarFigure(pieces: [piece])
        let posed = Set(FigurePose.standing.rotations.keys)
        for joints in figure.jointNames {
            #expect(joints.count == 17)
            #expect(posed.isSubset(of: joints))
        }
    }

    @Test func heightKeepsProportions() async throws {
        let figure = try await AvatarFigure()
        figure.setHeight(cm: 204)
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
