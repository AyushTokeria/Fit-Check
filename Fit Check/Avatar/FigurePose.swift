import simd

/// Joint rotations relative to the modelled A-pose, keyed by joint name.
nonisolated struct FigurePose: Sendable {
    private(set) var rotations: [String: simd_quatf] = [:]

    func rotation(for joint: String) -> simd_quatf {
        rotations[joint] ?? simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
    }

    static let standing: FigurePose = {
        var pose = FigurePose()
        pose.setPair("UpperArm", x: 4, y: 0, z: -22)
        pose.setPair("Forearm", x: -14, y: 0, z: -4)
        pose.setPair("Hand", x: -4, y: 0, z: 3)
        pose.setPair("Thigh", x: 0, y: 6, z: 1.5)
        pose.setPair("Foot", x: 0, y: 4, z: -1.5)
        return pose
    }()

    private mutating func set(_ joint: String, x: Float, y: Float, z: Float) {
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
