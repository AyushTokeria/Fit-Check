import SwiftUI

struct BraSizeEditSheet: View {
    let profile: BodyProfile
    @State private var edit: BraSizeEdit
    @Environment(\.dismiss) private var dismiss

    init(profile: BodyProfile) {
        self.profile = profile
        _edit = State(initialValue: BraSizeEdit(from: profile.braSize, defaultSystem: profile.region.braSystem))
    }

    var body: some View {
        EditSheet(title: "Bra size", detents: [.large]) {
            profile.updateBraSize(edit.size)
        } content: {
            VStack(spacing: 24) {
                Picker("Sizing system", selection: systemBinding) {
                    ForEach(BraSystem.allCases) { system in
                        Text(system.rawValue.uppercased()).tag(system)
                    }
                }
                .pickerStyle(.segmented)
                HStack(spacing: 24) {
                    labelled("Band") {
                        WheelPicker(
                            values: Array(BraSize.validBands),
                            selection: $edit.band,
                            accessibilityTitle: "Band size"
                        )
                    }
                    labelled("Cup") {
                        WheelPicker(
                            values: Array(edit.cups.indices),
                            selection: $edit.cupIndex,
                            accessibilityTitle: "Cup size",
                            label: { edit.cups[$0] }
                        )
                        .id(edit.system)
                    }
                }
                if profile.braSize != nil {
                    Button("Remove bra size", role: .destructive) {
                        profile.updateBraSize(nil)
                        dismiss()
                    }
                }
            }
        }
    }

    private var systemBinding: Binding<BraSystem> {
        Binding(get: { edit.system }, set: { edit.setSystem($0) })
    }

    private func labelled<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
            content()
        }
    }
}

#Preview("Size set") {
    BraSizeEditSheet(profile: .sample(bodyType: .fem, region: .us))
}

#Preview("Not set") {
    BraSizeEditSheet(profile: BodyProfile(region: .uk, bodyType: .masc, heightCm: 180))
}
