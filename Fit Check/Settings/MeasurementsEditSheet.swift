import SwiftUI

struct MeasurementsEditSheet: View {
    let profile: BodyProfile
    @State private var edit: MeasurementEdit
    @Environment(\.dismiss) private var dismiss

    init(profile: BodyProfile) {
        self.profile = profile
        _edit = State(initialValue: MeasurementEdit(
            original: profile.typedMeasurements,
            kinds: MeasurementKind.bodyKinds,
            units: profile.preferredUnits
        ))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(edit.kinds) { kind in
                        MeasurementField(
                            kind: kind,
                            text: binding(for: kind),
                            units: edit.units,
                            errorMessage: edit.message(for: kind)
                        )
                    }
                } footer: {
                    Text("Estimates are fine. Leave a field empty if you don't know it. Your avatar needs all of them.")
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Measurements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: save)
                        .disabled(!edit.isValid)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func binding(for kind: MeasurementKind) -> Binding<String> {
        Binding(
            get: { edit.inputs[kind] ?? "" },
            set: { edit.inputs[kind] = $0 }
        )
    }

    private func save() {
        if let values = edit.resolved() {
            profile.setMeasurements(values)
        }
        dismiss()
    }
}

#Preview("Full profile") {
    MeasurementsEditSheet(profile: .sample())
}

#Preview("No measurements") {
    MeasurementsEditSheet(profile: BodyProfile(region: .uk, bodyType: .masc, heightCm: 180))
}
