/// The only thing about the 3D avatar that varies between users.
nonisolated enum AvatarHeight {
    static let referenceCm = 170.0
    static let rangeCm = MeasurementKind.height.validRangeCm

    /// One factor for every axis, so proportions never change.
    static func scale(cm: Double) -> Float {
        guard cm.isFinite else { return 1 }
        return Float(min(max(cm, rangeCm.lowerBound), rangeCm.upperBound) / referenceCm)
    }
}
