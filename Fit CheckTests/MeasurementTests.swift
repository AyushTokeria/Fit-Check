import Testing
@testable import Fit_Check

struct MeasurementTests {

    @Test func rangesAreValidAndOrdered() {
        for kind in MeasurementKind.allCases {
            #expect(kind.validRangeCm.lowerBound > 0)
            #expect(kind.validRangeCm.lowerBound < kind.validRangeCm.upperBound)
        }
    }

    @Test func rangeBoundsAreInclusive() {
        let range = MeasurementKind.height.validRangeCm
        #expect(MeasurementKind.height.isValid(cm: range.lowerBound))
        #expect(MeasurementKind.height.isValid(cm: range.upperBound))
        #expect(!MeasurementKind.height.isValid(cm: range.lowerBound - 0.1))
        #expect(!MeasurementKind.height.isValid(cm: range.upperBound + 0.1))
    }

    @Test func typicalAdultValuesAreValid() {
        #expect(MeasurementKind.height.isValid(cm: 178))
        #expect(MeasurementKind.waist.isValid(cm: 82))
        #expect(MeasurementKind.inseam.isValid(cm: 81))
    }

    @Test func childAndLargeAdultValuesAreValid() {
        #expect(MeasurementKind.height.isValid(cm: 85))
        #expect(MeasurementKind.chest.isValid(cm: 50))
        #expect(MeasurementKind.waist.isValid(cm: 48))
        #expect(MeasurementKind.inseam.isValid(cm: 35))
        #expect(MeasurementKind.height.isValid(cm: 205))
        #expect(MeasurementKind.waist.isValid(cm: 160))
    }

    @Test func implausibleValuesAreRejected() {
        #expect(!MeasurementKind.height.isValid(cm: 0))
        #expect(!MeasurementKind.height.isValid(cm: -170))
        #expect(!MeasurementKind.waist.isValid(cm: 1000))
        #expect(!MeasurementKind.chest.isValid(cm: .nan))
    }

    @Test func centimetresConvertToInches() {
        #expect(abs(LengthConversion.inches(fromCm: 2.54) - 1) < 1e-9)
        #expect(abs(LengthConversion.inches(fromCm: 180) - 70.866) < 0.001)
    }

    @Test func inchesConvertToCentimetres() {
        #expect(abs(LengthConversion.cm(fromInches: 1) - 2.54) < 1e-9)
        #expect(abs(LengthConversion.cm(fromInches: 70) - 177.8) < 1e-9)
    }

    @Test func roundTripPreservesValue() {
        let original = 173.4
        let inches = LengthConversion.inches(fromCm: original)
        #expect(abs(LengthConversion.cm(fromInches: inches) - original) < 1e-9)
    }

    @Test func displayValueFollowsUnits() {
        #expect(LengthConversion.displayValue(cm: 180, units: .metric) == 180)
        #expect(abs(LengthConversion.displayValue(cm: 254, units: .imperial) - 100) < 1e-9)
        #expect(LengthConversion.cm(fromDisplayValue: 180, units: .metric) == 180)
        #expect(abs(LengthConversion.cm(fromDisplayValue: 100, units: .imperial) - 254) < 1e-9)
    }

    @Test func parseAcceptsMetricAndImperialText() throws {
        #expect(try MeasurementKind.height.parse("178", units: .metric).get() == 178)
        let cm = try MeasurementKind.height.parse("70", units: .imperial).get()
        #expect(abs(cm - 177.8) < 1e-9)
    }

    @Test func parseAcceptsCommaDecimalsAndWhitespace() throws {
        #expect(try MeasurementKind.waist.parse(" 82,5 ", units: .metric).get() == 82.5)
    }

    @Test func parseReportsEmptyNotANumberAndOutOfRange() {
        func failure(_ text: String, units: MeasurementUnits = .metric) -> MeasurementInputError? {
            if case .failure(let error) = MeasurementKind.height.parse(text, units: units) { error } else { nil }
        }
        #expect(failure("") == .empty)
        #expect(failure("   ") == .empty)
        #expect(failure("tall") == .notANumber)
        #expect(failure("nan") == .notANumber)
        #expect(failure("inf") == .notANumber)
        #expect(failure("17") == .outOfRange)
        #expect(failure("5000") == .outOfRange)
        #expect(failure("20", units: .imperial) == .outOfRange)
    }

    @Test func displayRangeValuesAreThemselvesValid() throws {
        for kind in MeasurementKind.allCases {
            for units in MeasurementUnits.allCases {
                let range = kind.displayRange(units: units)
                #expect(try kind.parse("\(range.lowerBound)", units: units).get() > 0)
                #expect(try kind.parse("\(range.upperBound)", units: units).get() > 0)
            }
        }
    }

    @Test func bodyKindsAreEveryKindExceptHeight() {
        #expect(!MeasurementKind.bodyKinds.contains(.height))
        #expect(MeasurementKind.bodyKinds.count == MeasurementKind.allCases.count - 1)
    }

    @Test func errorMessagesExplainTheProblem() {
        #expect(MeasurementKind.waist.message(for: .empty, units: .metric) == nil)
        #expect(MeasurementKind.waist.message(for: .notANumber, units: .metric) == "Enter a number.")
        #expect(MeasurementKind.waist.message(for: .outOfRange, units: .metric) == "Enter a value between 35 and 200 cm.")
        #expect(MeasurementKind.waist.message(for: .outOfRange, units: .imperial) == "Enter a value between 14 and 78 in.")
    }

    @Test func inputTextDropsUnneededDecimals() {
        #expect(MeasurementKind.inputText(cm: 82, units: .metric) == "82")
        #expect(MeasurementKind.inputText(cm: 82.5, units: .metric) == "82.5")
        #expect(MeasurementKind.inputText(cm: 82.46, units: .metric) == "82.5")
        #expect(MeasurementKind.inputText(cm: 82, units: .imperial) == "32.3")
        #expect(MeasurementKind.inputText(cm: 76.2, units: .imperial) == "30")
    }

    @Test func inputTextCanBeParsedBack() throws {
        for kind in MeasurementKind.bodyKinds {
            for units in MeasurementUnits.allCases {
                let range = kind.validRangeCm
                let cm = (range.lowerBound + range.upperBound) / 2
                let text = MeasurementKind.inputText(cm: cm, units: units)
                let parsed = try kind.parse(text, units: units).get()
                #expect(abs(parsed - cm) < 0.5)
            }
        }
    }

}
