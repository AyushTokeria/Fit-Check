import SwiftUI

struct SelfieStepView: View {
    @Bindable var draft: OnboardingDraft
    let onDesignInstead: () -> Void

    @State private var availability = CameraAccess.current()
    @State private var showingCamera = false
    @State private var isProcessing = false
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Take a selfie")
                .font(.largeTitle.bold())
            Text("Face the camera in good light. We'll crop it to your face and keep it on your device.")
                .font(.body)
                .foregroundStyle(.secondary)
            Spacer()
            preview
                .frame(maxWidth: .infinity)
            Spacer()
            controls
        }
        .fullScreenCover(isPresented: $showingCamera) {
            CameraPicker(
                onCapture: { image in
                    showingCamera = false
                    process(image)
                },
                onCancel: { showingCamera = false }
            )
            .ignoresSafeArea()
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                availability = CameraAccess.current()
            }
        }
    }

    @ViewBuilder
    private var preview: some View {
        if isProcessing {
            ProgressView()
                .frame(width: 220, height: 220)
        } else if let image = draft.selfieImage {
            image
                .resizable()
                .scaledToFill()
                .frame(width: 220, height: 220)
                .clipShape(Circle())
                .overlay { Circle().stroke(.quaternary, lineWidth: 4) }
        } else {
            Image(systemName: "person.crop.circle")
                .resizable()
                .scaledToFit()
                .frame(width: 220, height: 220)
                .foregroundStyle(.quaternary)
        }
    }

    @ViewBuilder
    private var controls: some View {
        VStack(spacing: 12) {
            switch availability {
            case .available:
                Button(draft.selfieData == nil ? "Take selfie" : "Retake") {
                    showingCamera = true
                }
                .buttonStyle(.borderedProminent)
                .disabled(isProcessing)
            case .denied:
                Text("Camera access is off for Fit Check. You can turn it on in Settings, or design a face instead.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                .buttonStyle(.bordered)
            case .unavailable:
                Text("This device can't take a selfie right now. The simulator has no camera. You can design a face instead.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            Button("Design a face instead", action: onDesignInstead)
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity)
    }

    private func process(_ image: UIImage) {
        isProcessing = true
        Task {
            let data = await SelfieProcessor.process(image)
            draft.faceSource = .selfie
            draft.selfieData = data
            isProcessing = false
        }
    }
}

#Preview {
    SelfieStepView(draft: OnboardingDraft(), onDesignInstead: {})
        .padding()
}
