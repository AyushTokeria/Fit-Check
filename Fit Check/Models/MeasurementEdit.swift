nonisolated struct MeasurementEdit {
    let kinds: [MeasurementKind]
    let units: MeasurementUnits
    var inputs: [MeasurementKind: String]
    private let original: [MeasurementKind: Double]
    private let initialInputs: [MeasurementKind: String]

    init(original: [MeasurementKind: Double], kinds: [MeasurementKind], units: MeasurementUnits) {
        self.kinds = kinds
        self.units = units
        self.original = original
        var texts: [MeasurementKind: String] = [:]
        for kind in kinds {
            if let cm = original[kind] {
                texts[kind] = MeasurementKind.inputText(cm: cm, units: units)
            }
        }
        initialInputs = texts
        inputs = texts
    }

    func isUnchanged(_ kind: MeasurementKind) -> Bool {
        (inputs[kind] ?? "") == (initialInputs[kind] ?? "")
    }

    func message(for kind: MeasurementKind) -> String? {
        if isUnchanged(kind) { return nil }
        guard case .failure(let error) = kind.parse(inputs[kind] ?? "", units: units) else { return nil }
        return kind.message(for: error, units: units)
    }

    func resolved() -> [MeasurementKind: Double]? {
        var values: [MeasurementKind: Double] = [:]
        for kind in kinds {
            if isUnchanged(kind) {
                if let cm = original[kind] { values[kind] = cm }
                continue
            }
            switch kind.parse(inputs[kind] ?? "", units: units) {
            case .success(let cm): values[kind] = cm
            case .failure(.empty): break
            case .failure: return nil
            }
        }
        return values
    }

    var isValid: Bool {
        resolved() != nil
    }
}
