import SwiftUI

struct FaceChoiceStepView: View {
    @Bindable var draft: OnboardingDraft
    let onChosen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Now, your face")
                .font(.largeTitle.bold())
                .fadeIn()
            Text("Use your own face, or design one that feels like you. You can change it any time in Settings.")
                .foregroundStyle(.secondary)
                .fadeIn(delay: 0.3)
            VStack(spacing: 12) {
                option(.selfie, title: "Use my own face", subtitle: "Take a selfie", symbol: "camera")
                option(.custom, title: "Design a face", subtitle: "Pick a look that feels like you", symbol: "paintpalette")
            }
            .padding(.top, 8)
            Spacer()
        }
    }

    private func option(_ source: FaceSource, title: String, subtitle: String, symbol: String) -> some View {
        Button {
            draft.faceSource = source
            onChosen()
        } label: {
            HStack(spacing: 16) {
                Image(systemName: symbol)
                    .font(.title)
                    .frame(width: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.quaternary, in: .rect(cornerRadius: 16))
            .overlay {
                if draft.faceSource == source {
                    RoundedRectangle(cornerRadius: 16).stroke(.tint, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(draft.faceSource == source ? .isSelected : [])
    }
}

#Preview {
    FaceChoiceStepView(draft: OnboardingDraft(), onChosen: {})
        .padding()
}
