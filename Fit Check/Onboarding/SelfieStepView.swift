import SwiftUI

struct SelfieStepView: View {
    @Bindable var draft: OnboardingDraft
    let onDesignInstead: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Take a selfie")
                .font(.largeTitle.bold())
            Text("Face the camera in good light. We'll crop it to your face and keep it on your device.")
                .font(.body)
                .foregroundStyle(.secondary)
            Spacer()
            SelfieCaptureView(selfieData: $draft.selfieData, onDesignInstead: onDesignInstead)
            Spacer()
        }
    }
}

#Preview {
    SelfieStepView(draft: OnboardingDraft(), onDesignInstead: {})
        .padding()
}
