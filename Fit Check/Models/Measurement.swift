nonisolated enum MeasurementKind: String, CaseIterable, Identifiable {
    case height
    case shoulders
    case chest
    case waist
    case hips
    case torsoLength
    case inseam
    case thigh

    var id: Self { self }

    var validRangeCm: ClosedRange<Double> {
        switch self {
        case .height: 120...230
        case .shoulders: 30...70
        case .chest: 60...160
        case .waist: 50...150
        case .hips: 60...160
        case .torsoLength: 30...70
        case .inseam: 55...105
        case .thigh: 35...90
        }
    }

    func isValid(cm: Double) -> Bool {
        validRangeCm.contains(cm)
    }
}

nonisolated enum LengthConversion {
    static let cmPerInch = 2.54

    static func inches(fromCm cm: Double) -> Double {
        cm / cmPerInch
    }

    static func cm(fromInches inches: Double) -> Double {
        inches * cmPerInch
    }

    static func displayValue(cm: Double, units: MeasurementUnits) -> Double {
        switch units {
        case .metric: cm
        case .imperial: inches(fromCm: cm)
        }
    }

    static func cm(fromDisplayValue value: Double, units: MeasurementUnits) -> Double {
        switch units {
        case .metric: value
        case .imperial: cm(fromInches: value)
        }
    }
}
