import SwiftUI

struct MeasurementsStepView: View {
    @Bindable var draft: OnboardingDraft
    @Environment(\.spelling) private var spelling

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Measurements")
                .font(.largeTitle.bold())
            Text("The rest of your body measurements shape your avatar. Estimates are fine. Just want a wardrobe? Tap Skip to continue without an avatar. You can add them later in Settings.")
                .foregroundStyle(.secondary)
            Form {
                Section("Body measurements") {
                    ForEach(OnboardingDraft.typedKinds) { kind in
                        MeasurementField(
                            kind: kind,
                            text: binding(for: kind),
                            units: draft.units,
                            errorMessage: errorMessage(for: kind)
                        )
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            Text("Even more \(spelling.personalized) measurements, like bra size, can be added later in Settings.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .opacity(0.7)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }

    private func binding(for kind: MeasurementKind) -> Binding<String> {
        Binding(
            get: { draft.inputs[kind] ?? "" },
            set: { draft.inputs[kind] = $0 }
        )
    }

    private func errorMessage(for kind: MeasurementKind) -> String? {
        guard case .failure(let error) = draft.result(for: kind) else { return nil }
        return kind.message(for: error, units: draft.units)
    }
}

#Preview {
    let draft = OnboardingDraft()
    draft.region = .uk
    return MeasurementsStepView(draft: draft)
        .padding()
}
