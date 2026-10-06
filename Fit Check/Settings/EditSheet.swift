import SwiftUI

struct EditSheet<Content: View>: View {
    let title: String
    var detents: Set<PresentationDetent> = [.medium]
    let onSave: () -> Void
    @ViewBuilder let content: Content
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                content
                Spacer()
            }
            .padding()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        onSave()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents(detents)
    }
}

struct HeightEditSheet: View {
    let profile: BodyProfile
    @State private var heightCm: Double

    init(profile: BodyProfile) {
        self.profile = profile
        _heightCm = State(initialValue: profile.heightCm)
    }

    var body: some View {
        EditSheet(title: "Height") {
            profile.updateHeight(cm: heightCm)
        } content: {
            HeightWheels(heightCm: $heightCm, units: profile.preferredUnits)
        }
    }
}

struct WeightEditSheet: View {
    let profile: BodyProfile
    @State private var weightKg: Double

    init(profile: BodyProfile) {
        self.profile = profile
        _weightKg = State(initialValue: profile.weightKg ?? 70)
    }

    var body: some View {
        EditSheet(title: "Weight") {
            profile.updateWeight(kg: weightKg)
        } content: {
            WeightWheels(weightKg: $weightKg, units: profile.preferredUnits)
        }
    }
}

#Preview("Height") {
    HeightEditSheet(profile: .sample())
}

#Preview("Weight") {
    WeightEditSheet(profile: .sample())
}
