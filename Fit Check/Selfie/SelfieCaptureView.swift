import SwiftUI

struct SelfieCaptureView: View {
    @Binding var selfieData: Data?
    var existingImage: Image?
    var onDesignInstead: (() -> Void)?

    @State private var availability = CameraAccess.current()
    @State private var showingCamera = false
    @State private var isProcessing = false
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    private var hasPhoto: Bool {
        selfieData != nil || existingImage != nil
    }

    var body: some View {
        VStack(spacing: 16) {
            preview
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
        } else if let image = selfieData.flatMap({ Image(imageData: $0) }) ?? existingImage {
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
                Button(hasPhoto ? "Retake" : "Take selfie") {
                    showingCamera = true
                }
                .buttonStyle(.borderedProminent)
                .disabled(isProcessing)
            case .denied:
                Text("Camera access is off for Fit Check. You can turn it on in Settings.")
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
                Text("This device can't take a selfie right now. The simulator has no camera.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            if let onDesignInstead {
                Button("Design a face instead", action: onDesignInstead)
                    .font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func process(_ image: UIImage) {
        isProcessing = true
        Task {
            let data = await SelfieProcessor.process(image)
            if let data {
                selfieData = data
            }
            isProcessing = false
        }
    }
}

#Preview {
    @Previewable @State var data: Data?
    SelfieCaptureView(selfieData: $data, onDesignInstead: {})
        .padding()
}
