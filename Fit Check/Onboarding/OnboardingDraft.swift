import Foundation
import Observation

@Observable
final class OnboardingDraft {
    var region: Region?
    var bodyType: BodyType?
    var fitPreference = FitPreference.regular
    var heightCm = 170.0
    var weightKg = 70.0
    var inputs: [MeasurementKind: String] = [:]
    private var unitsOverride: MeasurementUnits?

    static let typedKinds = MeasurementKind.allCases.filter { $0 != .height }

    var heightWholeCm: Int {
        get { HeightWheel.wholeCm(heightCm) }
        set { heightCm = Double(newValue) }
    }

    var heightFeet: Int {
        get { HeightWheel.feetAndInches(cm: heightCm).feet }
        set { heightCm = HeightWheel.cm(settingFeet: newValue, in: heightCm) }
    }

    var heightInches: Int {
        get { HeightWheel.feetAndInches(cm: heightCm).inches }
        set { heightCm = HeightWheel.cm(settingInches: newValue, in: heightCm) }
    }

    var weightWholeKg: Int {
        get { WeightWheel.wholeKg(weightKg) }
        set { weightKg = Double(newValue) }
    }

    var weightWholePounds: Int {
        get { WeightWheel.wholePounds(fromKg: weightKg) }
        set { weightKg = WeightWheel.kg(fromPounds: newValue) }
    }

    var units: MeasurementUnits {
        unitsOverride ?? region?.defaultUnits ?? .metric
    }

    func setUnits(_ newUnits: MeasurementUnits) {
        guard newUnits != units else { return }
        for kind in Self.typedKinds {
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
        Self.typedKinds.allSatisfy { cm(for: $0) != nil }
    }

    func canAdvance(from step: OnboardingStep) -> Bool {
        switch step {
        case .region: region != nil
        case .avatarChoice: bodyType != nil
        case .measurements: measurementsComplete
        case .welcome, .tagline, .personalise, .units, .height, .weight, .fitPreference, .facePhoto, .avatarPreview: true
        }
    }

    func makeProfile(skippingMeasurements: Bool = false) -> BodyProfile? {
        guard let region, let bodyType else { return nil }
        var values: [MeasurementKind: Double] = [:]
        if !skippingMeasurements {
            for kind in Self.typedKinds {
                guard let cm = cm(for: kind) else { return nil }
                values[kind] = cm
            }
        }
        return BodyProfile(
            region: region,
            bodyType: bodyType,
            preferredUnits: units,
            fitPreference: fitPreference,
            heightCm: heightCm,
            weightKg: weightKg,
            shouldersCm: values[.shoulders],
            chestCm: values[.chest],
            waistCm: values[.waist],
            hipsCm: values[.hips],
            torsoLengthCm: values[.torsoLength],
            inseamCm: values[.inseam],
            thighCm: values[.thigh]
        )
    }
}
