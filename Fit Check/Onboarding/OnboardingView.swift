import SwiftData
import SwiftUI

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var step = OnboardingStep.welcome

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                ProgressView(
                    value: Double(step.rawValue + 1),
                    total: Double(OnboardingStep.allCases.count)
                )
                Spacer()
                Text(step.title)
                    .font(.largeTitle.bold())
                Spacer()
                HStack {
                    if let previous = step.previous {
                        Button("Back") { step = previous }
                            .buttonStyle(.bordered)
                    }
                    if step.isSkippable, let next = step.next {
                        Button("Skip") { step = next }
                            .buttonStyle(.bordered)
                    }
                    Spacer()
                    Button(step.isLast ? "Finish" : "Next", action: advance)
                        .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func advance() {
        if let next = step.next {
            step = next
        } else {
            // Placeholder until the real steps collect and save the user's own profile.
            modelContext.insert(BodyProfile.sample())
        }
    }
}

#Preview(traits: .sampleData) {
    OnboardingView()
}
