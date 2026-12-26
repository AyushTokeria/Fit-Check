import Foundation

nonisolated enum BodyFormat {
    static func height(cm: Double, units: MeasurementUnits) -> String {
        switch units {
        case .metric:
            return "\(HeightWheel.wholeCm(cm)) cm"
        case .imperial:
            let height = HeightWheel.feetAndInches(cm: cm)
            return "\(height.feet) ft \(height.inches) in"
        }
    }

    static func weight(kg: Double, units: MeasurementUnits) -> String {
        switch units {
        case .metric: "\(WeightWheel.wholeKg(kg)) kg"
        case .imperial: "\(WeightWheel.wholePounds(fromKg: kg)) lbs"
        }
    }

    static func length(cm: Double, units: MeasurementUnits, locale: Locale = .current) -> String {
        let value = LengthConversion.displayValue(cm: cm, units: units)
        let number = value.formatted(.number.precision(.fractionLength(0...1)).locale(locale))
        return "\(number) \(units.symbol)"
    }
}
