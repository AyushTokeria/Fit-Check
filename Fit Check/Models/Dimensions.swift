import Foundation

nonisolated enum WeightConversion {
    static let kgPerPound = 0.45359237

    static func pounds(fromKg kg: Double) -> Double {
        kg / kgPerPound
    }

    static func kg(fromPounds pounds: Double) -> Double {
        pounds * kgPerPound
    }
}

nonisolated enum HeightWheel {
    static let centimetres: ClosedRange<Int> = {
        let range = MeasurementKind.height.validRangeCm
        return Int(range.lowerBound.rounded(.up))...Int(range.upperBound.rounded(.down))
    }()

    static let totalInches: ClosedRange<Int> = {
        let range = MeasurementKind.height.validRangeCm
        let lower = LengthConversion.inches(fromCm: range.lowerBound).rounded(.up)
        let upper = LengthConversion.inches(fromCm: range.upperBound).rounded(.down)
        return Int(lower)...Int(upper)
    }()

    static var feet: ClosedRange<Int> {
        (totalInches.lowerBound / 12)...(totalInches.upperBound / 12)
    }

    static func inches(forFeet feet: Int) -> ClosedRange<Int> {
        let feet = clamp(feet, to: Self.feet)
        let lower = max(0, totalInches.lowerBound - feet * 12)
        let upper = min(11, totalInches.upperBound - feet * 12)
        return lower...upper
    }

    static func wholeCm(_ cm: Double) -> Int {
        clamp(Int(cm.rounded()), to: centimetres)
    }

    static func feetAndInches(cm: Double) -> (feet: Int, inches: Int) {
        let total = clamp(Int(LengthConversion.inches(fromCm: cm).rounded()), to: totalInches)
        return (total / 12, total % 12)
    }

    static func cm(feet: Int, inches: Int) -> Double {
        let feet = clamp(feet, to: Self.feet)
        let inches = clamp(inches, to: self.inches(forFeet: feet))
        return LengthConversion.cm(fromInches: Double(feet * 12 + inches))
    }

    static func cm(settingFeet feet: Int, in cm: Double) -> Double {
        self.cm(feet: feet, inches: feetAndInches(cm: cm).inches)
    }

    static func cm(settingInches inches: Int, in cm: Double) -> Double {
        self.cm(feet: feetAndInches(cm: cm).feet, inches: inches)
    }

    private static func clamp(_ value: Int, to range: ClosedRange<Int>) -> Int {
        min(max(value, range.lowerBound), range.upperBound)
    }
}

nonisolated enum WeightWheel {
    static let validRangeKg: ClosedRange<Double> = 5...250

    static let kilograms: ClosedRange<Int> = 5...250

    static let pounds: ClosedRange<Int> = {
        let lower = WeightConversion.pounds(fromKg: validRangeKg.lowerBound).rounded(.up)
        let upper = WeightConversion.pounds(fromKg: validRangeKg.upperBound).rounded(.down)
        return Int(lower)...Int(upper)
    }()

    static func wholeKg(_ kg: Double) -> Int {
        clamp(Int(kg.rounded()), to: kilograms)
    }

    static func wholePounds(fromKg kg: Double) -> Int {
        clamp(Int(WeightConversion.pounds(fromKg: kg).rounded()), to: pounds)
    }

    static func kg(fromPounds pounds: Int) -> Double {
        WeightConversion.kg(fromPounds: Double(clamp(pounds, to: Self.pounds)))
    }

    private static func clamp(_ value: Int, to range: ClosedRange<Int>) -> Int {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
