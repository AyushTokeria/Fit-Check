import SwiftUI

struct MeasurementsStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Measurements")
                .font(.largeTitle.bold())
            Text("These shape your avatar. Estimates are fine, and you can change them later.")
                .foregroundStyle(.secondary)
            Form {
                Section {
                    Picker("Units", selection: unitsBinding) {
                        ForEach(MeasurementUnits.allCases) { units in
                            Text(units.displayName).tag(units)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Body measurements") {
                    ForEach(MeasurementKind.allCases) { kind in
                        row(for: kind)
                    }
                }
                Section("Fit preference") {
                    Picker("Fit preference", selection: $draft.fitPreference) {
                        ForEach(FitPreference.allCases) { fit in
                            Text(fit.displayName).tag(fit)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var unitsBinding: Binding<MeasurementUnits> {
        Binding(get: { draft.units }, set: { draft.setUnits($0) })
    }

    private func row(for kind: MeasurementKind) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(kind.displayName)
                Spacer()
                TextField("0", text: binding(for: kind))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text(draft.units.symbol)
                    .foregroundStyle(.secondary)
            }
            if let message = errorMessage(for: kind) {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private func binding(for kind: MeasurementKind) -> Binding<String> {
        Binding(
            get: { draft.inputs[kind] ?? "" },
            set: { draft.inputs[kind] = $0 }
        )
    }

    private func errorMessage(for kind: MeasurementKind) -> String? {
        switch draft.result(for: kind) {
        case .success, .failure(.empty):
            return nil
        case .failure(.notANumber):
            return "Enter a number."
        case .failure(.outOfRange):
            let range = kind.displayRange(units: draft.units)
            return "Enter a value between \(Int(range.lowerBound)) and \(Int(range.upperBound)) \(draft.units.symbol)."
        }
    }
}

#Preview {
    let draft = OnboardingDraft()
    draft.region = .uk
    return MeasurementsStepView(draft: draft)
        .padding()
}
