import SwiftData
import SwiftUI

struct ProfileView: View {
    @Query private var profiles: [BodyProfile]

    var body: some View {
        Group {
            if let profile = profiles.first {
                ProfileForm(profile: profile)
            } else {
                ContentUnavailableView(
                    "No profile yet",
                    systemImage: "person.crop.circle",
                    description: Text("Your measurements and preferences will appear here.")
                )
            }
        }
        .navigationTitle("Settings")
    }
}

private struct ProfileForm: View {
    @Bindable var profile: BodyProfile
    @Environment(\.modelContext) private var modelContext
    @State private var confirmingDelete = false
    @State private var deleteFailed = false
    @State private var editing: EditableField?

    private enum EditableField: Identifiable {
        case height
        case weight
        case measurements

        var id: Self { self }
    }

    var body: some View {
        Form {
            Section("Preferences") {
                Picker("Region", selection: $profile.region) {
                    ForEach(Region.allCases) { region in
                        Text(region.displayName).tag(region)
                    }
                }
                Picker("Units", selection: $profile.preferredUnits) {
                    ForEach(MeasurementUnits.allCases) { units in
                        Text(units.displayName).tag(units)
                    }
                }
                Picker("Fit preference", selection: $profile.fitPreference) {
                    ForEach(FitPreference.allCases) { fit in
                        Text(fit.displayName).tag(fit)
                    }
                }
            }
            Section("Body") {
                editableRow(
                    "Height",
                    BodyFormat.height(cm: profile.heightCm, units: profile.preferredUnits),
                    field: .height
                )
                editableRow(
                    "Weight",
                    profile.weightKg.map { BodyFormat.weight(kg: $0, units: profile.preferredUnits) },
                    field: .weight
                )
                ForEach(MeasurementKind.bodyKinds) { kind in
                    editableRow(
                        kind.displayName,
                        profile.cm(for: kind).map { BodyFormat.length(cm: $0, units: profile.preferredUnits) },
                        field: .measurements
                    )
                }
            }
            Section("Additional personalization") {
                row("Bra size", profile.braSize?.displayText)
            }
            Section {
                Button("Delete all my data", role: .destructive) {
                    confirmingDelete = true
                }
            }
        }
        .onChange(of: profile.region) { profile.updatedAt = .now }
        .onChange(of: profile.preferredUnits) { profile.updatedAt = .now }
        .onChange(of: profile.fitPreference) { profile.updatedAt = .now }
        .sheet(item: $editing) { field in
            switch field {
            case .height: HeightEditSheet(profile: profile)
            case .weight: WeightEditSheet(profile: profile)
            case .measurements: MeasurementsEditSheet(profile: profile)
            }
        }
        .confirmationDialog("Delete all your data?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive, action: deleteAllData)
        } message: {
            Text("This removes your profile and measurements from this device and restarts setup. It can't be undone.")
        }
        .alert("Couldn't delete your data", isPresented: $deleteFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func row(_ title: String, _ value: String?) -> some View {
        LabeledContent(title) {
            valueText(value)
        }
    }

    private func editableRow(_ title: String, _ value: String?, field: EditableField) -> some View {
        Button {
            editing = field
        } label: {
            HStack {
                Text(title)
                    .foregroundStyle(.primary)
                Spacer()
                valueText(value)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edit \(title.lowercased())")
    }

    private func valueText(_ value: String?) -> some View {
        Text(value ?? "Not set")
            .foregroundStyle(.secondary)
    }

    private func deleteAllData() {
        do {
            try AppSchema.deleteAllData(in: modelContext)
        } catch {
            deleteFailed = true
        }
    }
}

#Preview("Full profile", traits: .sampleProfile) {
    NavigationStack {
        ProfileView()
    }
}

#Preview("No profile", traits: .sampleData) {
    NavigationStack {
        ProfileView()
    }
}
