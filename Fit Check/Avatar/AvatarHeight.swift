import Foundation

nonisolated struct AvatarHeight: Equatable, Sendable {
    static let range: ClosedRange<Double> = 1.20...2.10
    static let reference = 1.70

    let metres: Double

    init(metres: Double) {
        self.metres = metres.isFinite
            ? min(max(metres, Self.range.lowerBound), Self.range.upperBound)
            : Self.reference
    }

    /// One factor for every axis, so proportions never change.
    var scale: Float {
        Float(metres / Self.reference)
    }

    var formatted: String {
        Measurement(value: metres, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .personHeight))
    }
}
