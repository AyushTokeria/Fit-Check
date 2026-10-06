import Foundation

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

    static let bodyKinds = allCases.filter { $0 != .height }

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

    var displayName: String {
        switch self {
        case .height: "Height"
        case .shoulders: "Shoulders"
        case .chest: "Chest"
        case .waist: "Waist"
        case .hips: "Hips"
        case .torsoLength: "Torso length"
        case .inseam: "Inseam"
        case .thigh: "Thigh"
        }
    }

    func isValid(cm: Double) -> Bool {
        validRangeCm.contains(cm)
    }

    func displayRange(units: MeasurementUnits) -> ClosedRange<Double> {
        let lower = LengthConversion.displayValue(cm: validRangeCm.lowerBound, units: units)
        let upper = LengthConversion.displayValue(cm: validRangeCm.upperBound, units: units)
        return lower.rounded(.up)...upper.rounded(.down)
    }

    func message(for error: MeasurementInputError, units: MeasurementUnits) -> String? {
        switch error {
        case .empty:
            return nil
        case .notANumber:
            return "Enter a number."
        case .outOfRange:
            let range = displayRange(units: units)
            return "Enter a value between \(Int(range.lowerBound)) and \(Int(range.upperBound)) \(units.symbol)."
        }
    }

    static func inputText(cm: Double, units: MeasurementUnits) -> String {
        let value = LengthConversion.displayValue(cm: cm, units: units)
        let rounded = (value * 10).rounded() / 10
        return rounded == rounded.rounded() ? String(Int(rounded)) : String(format: "%.1f", rounded)
    }

    func parse(_ text: String, units: MeasurementUnits) -> Result<Double, MeasurementInputError> {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return .failure(.empty) }
        guard let value = Double(trimmed.replacingOccurrences(of: ",", with: ".")), value.isFinite else {
            return .failure(.notANumber)
        }
        let cm = LengthConversion.cm(fromDisplayValue: value, units: units)
        return isValid(cm: cm) ? .success(cm) : .failure(.outOfRange)
    }
}

nonisolated enum MeasurementInputError: Error {
    case empty
    case notANumber
    case outOfRange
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
