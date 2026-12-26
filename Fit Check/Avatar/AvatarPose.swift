import Foundation

nonisolated enum AvatarPose: Equatable {
    case standing
    case walking(phase: Double)

    static let legSwingDegrees = 18.0
    static let armSwingDegrees = 14.0
    static let restingArmDegrees = 4.0

    var legSwing: Double {
        switch self {
        case .standing: 0
        case .walking(let phase): sin(phase * 2 * .pi) * Self.legSwingDegrees
        }
    }

    var armSwing: Double {
        switch self {
        case .standing: 0
        case .walking(let phase): -sin(phase * 2 * .pi) * Self.armSwingDegrees
        }
    }

    var bob: Double {
        switch self {
        case .standing: 0
        case .walking(let phase): abs(sin(phase * 2 * .pi))
        }
    }
}
