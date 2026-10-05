import Foundation
import Observation

@Observable
final class OnboardingDraft {
    var region: Region?
    var bodyType: BodyType?
    var fitPreference = FitPreference.regular
    var inputs: [MeasurementKind: String] = [:]
    private var unitsOverride: MeasurementUnits?

    var units: MeasurementUnits {
        unitsOverride ?? region?.defaultUnits ?? .metric
    }

    func setUnits(_ newUnits: MeasurementUnits) {
        guard newUnits != units else { return }
        for kind in MeasurementKind.allCases {
            if let cm = cm(for: kind) {
                let value = LengthConversion.displayValue(cm: cm, units: newUnits)
                inputs[kind] = String(format: "%.1f", value)
            }
        }
        unitsOverride = newUnits
    }

    func result(for kind: MeasurementKind) -> Result<Double, MeasurementInputError> {
        kind.parse(inputs[kind] ?? "", units: units)
    }

    func cm(for kind: MeasurementKind) -> Double? {
        try? result(for: kind).get()
    }

    var measurementsComplete: Bool {
        MeasurementKind.allCases.allSatisfy { cm(for: $0) != nil }
    }

    func canAdvance(from step: OnboardingStep) -> Bool {
        switch step {
        case .region: region != nil
        case .bodyType: bodyType != nil
        case .measurements: measurementsComplete
        case .welcome, .facePhoto, .avatarPreview: true
        }
    }

    func makeProfile() -> BodyProfile? {
        guard
            let region, let bodyType,
            let height = cm(for: .height),
            let shoulders = cm(for: .shoulders),
            let chest = cm(for: .chest),
            let waist = cm(for: .waist),
            let hips = cm(for: .hips),
            let torsoLength = cm(for: .torsoLength),
            let inseam = cm(for: .inseam),
            let thigh = cm(for: .thigh)
        else { return nil }
        return BodyProfile(
            region: region,
            bodyType: bodyType,
            preferredUnits: units,
            fitPreference: fitPreference,
            heightCm: height,
            shouldersCm: shoulders,
            chestCm: chest,
            waistCm: waist,
            hipsCm: hips,
            torsoLengthCm: torsoLength,
            inseamCm: inseam,
            thighCm: thigh
        )
    }
}
