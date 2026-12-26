import Foundation
import simd

/// Joint rotations relative to the modelled A-pose, keyed by joint name.
nonisolated struct AvatarPose: Sendable {
    private(set) var rotations: [String: simd_quatf] = [:]

    func rotation(for joint: String) -> simd_quatf {
        rotations[joint] ?? simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
    }

    /// A relaxed stance with slow breathing and head movement. `time` is in seconds.
    static func standing(at time: TimeInterval = 0) -> AvatarPose {
        let breath = Float(sin(time * 1.6))
        let drift = Float(sin(time * 0.45))
        let nod = Float(sin(time * 0.7))

        var pose = AvatarPose()
        pose.set("spine", x: 0.5 * breath)
        pose.set("chest", x: -0.9 * breath)
        pose.set("neck", x: 0.4 * breath, y: 2 * drift)
        pose.set("head", x: 0.8 * nod, y: 3 * drift)
        pose.setPair("UpperArm", x: 4 + 0.6 * breath, y: 0, z: -22 + 0.6 * breath)
        pose.setPair("Forearm", x: -14 + 0.8 * breath, y: 0, z: -4)
        pose.setPair("Hand", x: -4, y: 0, z: 3)
        pose.setPair("Thigh", x: 0, y: 6, z: 1.5)
        pose.setPair("Foot", x: 0, y: 4, z: -1.5)
        return pose
    }

    private mutating func set(_ joint: String, x: Float = 0, y: Float = 0, z: Float = 0) {
        let toRadians = Float.pi / 180
        let aboutX = simd_quatf(angle: x * toRadians, axis: SIMD3<Float>(1, 0, 0))
        let aboutY = simd_quatf(angle: y * toRadians, axis: SIMD3<Float>(0, 1, 0))
        let aboutZ = simd_quatf(angle: z * toRadians, axis: SIMD3<Float>(0, 0, 1))
        rotations[joint] = aboutZ * aboutY * aboutX
    }

    private mutating func setPair(_ joint: String, x: Float, y: Float, z: Float) {
        set("left" + joint, x: x, y: y, z: z)
        set("right" + joint, x: x, y: -y, z: -z)
    }
}
