import Testing
@testable import Fit_Check

struct MeasurementEditTests {

    private let full: [MeasurementKind: Double] = [
        .shoulders: 46, .chest: 98, .waist: 82, .hips: 98,
        .torsoLength: 50, .inseam: 81, .thigh: 58,
    ]

    private func edit(_ original: [MeasurementKind: Double]? = nil, units: MeasurementUnits = .metric) -> MeasurementEdit {
        MeasurementEdit(original: original ?? full, kinds: MeasurementKind.bodyKinds, units: units)
    }

    @Test func startsWithTheCurrentValuesAsText() {
        let edit = edit()
        #expect(edit.inputs[.waist] == "82")
        #expect(edit.inputs[.shoulders] == "46")
        #expect(edit.isValid)
    }

    @Test func missingValuesStartEmpty() {
        let edit = edit([.waist: 82])
        #expect(edit.inputs[.hips] == nil)
        #expect(edit.resolved() == [.waist: 82])
    }

    @Test func unchangedValuesKeepTheirExactStoredValue() {
        let precise = edit([.waist: 82.46], units: .metric)
        #expect(precise.inputs[.waist] == "82.5")
        #expect(precise.resolved()?[.waist] == 82.46)
        let imperial = edit([.waist: 82], units: .imperial)
        #expect(imperial.resolved()?[.waist] == 82)
    }

    @Test func editedValuesAreParsedIntoCentimetres() {
        var edit = edit()
        edit.inputs[.waist] = "90"
        #expect(edit.resolved()?[.waist] == 90)
        #expect(edit.resolved()?[.hips] == 98)

        var imperial = edit
        imperial = MeasurementEdit(original: full, kinds: MeasurementKind.bodyKinds, units: .imperial)
        imperial.inputs[.waist] = "36"
        #expect(abs((imperial.resolved()?[.waist] ?? 0) - 91.44) < 1e-9)
    }

    @Test func clearingAFieldRemovesTheValue() {
        var edit = edit()
        edit.inputs[.waist] = ""
        #expect(edit.isValid)
        #expect(edit.resolved()?[.waist] == nil)
        #expect(edit.resolved()?[.hips] == 98)
    }

    @Test func fillingInAPreviouslyEmptyFieldAddsIt() {
        var edit = edit([.waist: 82])
        edit.inputs[.chest] = "100"
        #expect(edit.resolved() == [.waist: 82, .chest: 100])
    }

    @Test func invalidTextBlocksSavingAndExplainsWhy() {
        var edit = edit()
        edit.inputs[.waist] = "abc"
        #expect(!edit.isValid)
        #expect(edit.resolved() == nil)
        #expect(edit.message(for: .waist) == "Enter a number.")
        edit.inputs[.waist] = "5000"
        #expect(!edit.isValid)
        #expect(edit.message(for: .waist) == "Enter a value between 35 and 200 cm.")
        edit.inputs[.waist] = "82"
        #expect(edit.isValid)
        #expect(edit.message(for: .waist) == nil)
    }

    @Test func clearedAndUnchangedFieldsShowNoMessage() {
        var edit = edit()
        #expect(MeasurementKind.bodyKinds.allSatisfy { edit.message(for: $0) == nil })
        edit.inputs[.waist] = ""
        #expect(edit.message(for: .waist) == nil)
    }

    @Test func aLoneInvalidFieldDoesNotHideOtherEdits() {
        var edit = edit()
        edit.inputs[.hips] = "104"
        edit.inputs[.thigh] = "x"
        #expect(edit.resolved() == nil)
        #expect(edit.message(for: .hips) == nil)
        #expect(edit.message(for: .thigh) != nil)
    }

}
