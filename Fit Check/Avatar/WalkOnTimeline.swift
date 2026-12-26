import Foundation

nonisolated struct WalkOnTimeline {
    struct Frame: Equatable {
        let progress: Double
        let scale: Double
        let rise: Double
        let pose: AvatarPose
    }

    static let walkDuration = 4.0
    static let holdDuration = 0.4
    static let cycles = 6.0
    static let startScale = 0.36
    static let startRise = 0.1

    static var totalDuration: Double {
        walkDuration + holdDuration
    }

    static func frame(at time: Double) -> Frame {
        let progress = min(max(time / walkDuration, 0), 1)
        let eased = 1 - (1 - progress) * (1 - progress)
        return Frame(
            progress: progress,
            scale: startScale + (1 - startScale) * eased,
            rise: startRise * (1 - eased),
            pose: progress >= 1 ? .standing : .walking(phase: cycles * progress)
        )
    }

    static func isFinished(at time: Double) -> Bool {
        time >= totalDuration
    }
}
