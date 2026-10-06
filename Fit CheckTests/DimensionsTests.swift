import Testing
@testable import Fit_Check

struct DimensionsTests {

    @Test func heightRangesMatchTheValidHeight() {
        #expect(HeightWheel.centimetres == 70...250)
        #expect(HeightWheel.totalInches == 28...98)
        #expect(HeightWheel.feet == 2...8)
    }

    @Test func inchesRangeDependsOnFeet() {
        #expect(HeightWheel.inches(forFeet: 2) == 4...11)
        #expect(HeightWheel.inches(forFeet: 5) == 0...11)
        #expect(HeightWheel.inches(forFeet: 8) == 0...2)
    }

    @Test func inchesRangeClampsOutOfRangeFeet() {
        #expect(HeightWheel.inches(forFeet: 0) == HeightWheel.inches(forFeet: 2))
        #expect(HeightWheel.inches(forFeet: 20) == HeightWheel.inches(forFeet: 8))
    }

    @Test func everySelectableFeetAndInchesIsAValidHeightAndRoundTrips() {
        for feet in HeightWheel.feet {
            for inches in HeightWheel.inches(forFeet: feet) {
                let cm = HeightWheel.cm(feet: feet, inches: inches)
                #expect(MeasurementKind.height.isValid(cm: cm))
                let back = HeightWheel.feetAndInches(cm: cm)
                #expect(back.feet == feet && back.inches == inches)
            }
        }
    }

    @Test func feetAndInchesAreClampedIntoTheValidRange() {
        #expect(HeightWheel.feetAndInches(cm: 10).feet == 2)
        #expect(HeightWheel.feetAndInches(cm: 10).inches == 4)
        #expect(HeightWheel.feetAndInches(cm: 400).feet == 8)
        #expect(HeightWheel.feetAndInches(cm: 400).inches == 2)
        #expect(MeasurementKind.height.isValid(cm: HeightWheel.cm(feet: 1, inches: 0)))
        #expect(MeasurementKind.height.isValid(cm: HeightWheel.cm(feet: 9, inches: 11)))
    }

    @Test func wholeCentimetresAreRoundedAndClamped() {
        #expect(HeightWheel.wholeCm(177.6) == 178)
        #expect(HeightWheel.wholeCm(5) == 70)
        #expect(HeightWheel.wholeCm(999) == 250)
    }

    @Test func weightRangesCoverKilogramsAndPounds() {
        #expect(WeightWheel.kilograms == 5...250)
        #expect(WeightWheel.pounds == 12...551)
    }

    @Test func everyPoundValueIsAValidWeightAndRoundTrips() {
        for pounds in WeightWheel.pounds {
            let kg = WeightWheel.kg(fromPounds: pounds)
            #expect(WeightWheel.validRangeKg.contains(kg))
            #expect(WeightWheel.wholePounds(fromKg: kg) == pounds)
        }
    }

    @Test func weightConversionMatchesKnownValues() {
        #expect(abs(WeightConversion.pounds(fromKg: 1) - 2.20462) < 0.0001)
        #expect(abs(WeightConversion.kg(fromPounds: 1) - 0.45359237) < 1e-9)
        #expect(WeightWheel.wholePounds(fromKg: 70) == 154)
    }

    @Test func wholeWeightsAreRoundedAndClamped() {
        #expect(WeightWheel.wholeKg(70.4) == 70)
        #expect(WeightWheel.wholeKg(1) == 5)
        #expect(WeightWheel.wholeKg(1000) == 250)
        #expect(WeightWheel.wholePounds(fromKg: 1) == 12)
        #expect(WeightWheel.wholePounds(fromKg: 1000) == 551)
    }

}
