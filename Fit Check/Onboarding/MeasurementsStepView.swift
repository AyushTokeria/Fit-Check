import SwiftUI

struct MeasurementsStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Measurements")
                .font(.largeTitle.bold())
            Text("The rest of your body measurements shape your avatar. Estimates are fine. Just want a wardrobe? Tap Skip to continue without an avatar. You can add them later in Settings.")
                .foregroundStyle(.secondary)
            Form {
                Section("Body measurements") {
                    ForEach(OnboardingDraft.typedKinds) { kind in
                        row(for: kind)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            Text("Even more personalised measurements, like bra size, can be added later in Settings.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .opacity(0.7)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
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
