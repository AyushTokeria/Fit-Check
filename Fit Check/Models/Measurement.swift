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
        case .height: 70...250
        case .shoulders: 20...75
        case .chest: 40...200
        case .waist: 35...200
        case .hips: 40...200
        case .torsoLength: 15...80
        case .inseam: 20...115
        case .thigh: 15...110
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
