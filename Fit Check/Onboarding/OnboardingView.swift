import SwiftData
import SwiftUI

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.imageStore) private var imageStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: OnboardingStep
    @State private var draft = OnboardingDraft()
    @State private var goingBack = false
    @State private var finished = false
    @State private var instantSwitch = false

    init(initialStep: OnboardingStep = .welcome) {
        _step = State(initialValue: initialStep)
    }

    var body: some View {
        VStack(spacing: 24) {
            ProgressView(value: progress ?? 0)
                .opacity(progress == nil ? 0 : 1)
                .animation(.easeInOut, value: progress == nil)
            ZStack {
                content
                    .id(step)
                    .transition(pageTransition)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            bottomBar
        }
        .padding()
        .environment(\.spelling, Spelling(region: draft.region))
        .contentShape(Rectangle())
        .onTapGesture {
            if step.navigation == .tapAnywhere {
                advance()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .welcome:
            WelcomeStepView()
        case .tagline:
            TaglineStepView()
        case .avatarChoice:
            AvatarChoiceStepView(draft: draft, onChosen: advance)
        case .personalise:
            PersonaliseStepView()
        case .region:
            RegionStepView(draft: draft)
        case .units:
            UnitsStepView(draft: draft)
        case .height:
            HeightStepView(draft: draft)
        case .weight:
            WeightStepView(draft: draft)
        case .measurements:
            MeasurementsStepView(draft: draft)
        case .fitPreference:
            FitPreferenceStepView(draft: draft)
        case .faceChoice:
            FaceChoiceStepView(draft: draft, onChosen: advance)
        case .skinTone:
            SkinToneStepView(draft: draft)
        case .faceCustomiser:
            FaceCustomiserStepView(draft: draft)
        case .selfie:
            SelfieStepView(draft: draft, onDesignInstead: designInstead)
                .font(.largeTitle.bold())
        case .ready:
            ReadyStepView()
        case .finale:
            FinaleStepView(
                appearance: draft.appearance,
                facePhoto: draft.selfieImage,
                onFinished: { finish() }
            )
        }
    }

    private var progress: Double? {
        draft.flow.progress(for: step)
    }

    private var bottomBar: some View {
        HStack {
            if step != .finale, let previous = draft.flow.previous(before: step) {
                Button {
                    go(to: previous, backwards: true)
                } label: {
                    Label("Back", systemImage: "chevron.left")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .opacity(0.6)
            }
            Spacer()
            if step.navigation == .tapAnywhere {
                Button("Continue", action: advance)
                    .opacity(0)
                    .allowsHitTesting(false)
            }
            if step.navigation == .buttons {
                if step.isSkippable {
                    Button("Skip", action: skip)
                        .buttonStyle(.bordered)
                }
                Button("Next", action: advance)
                    .buttonStyle(.borderedProminent)
                    .disabled(!draft.canAdvance(from: step))
            }
        }
        .frame(minHeight: 44)
    }

    private var pageTransition: AnyTransition {
        if instantSwitch {
            return .identity
        }
        if reduceMotion {
            return .opacity
        }
        return .asymmetric(
            insertion: .move(edge: goingBack ? .leading : .trailing),
            removal: .move(edge: goingBack ? .trailing : .leading)
        )
    }

    private func go(to target: OnboardingStep, backwards: Bool) {
        goingBack = backwards
        instantSwitch = target == .finale
        Task {
            withAnimation(.easeInOut(duration: 0.45)) {
                step = target
            }
        }
    }

    private func advance() {
        if let next = draft.flow.next(after: step) {
            go(to: next, backwards: false)
        } else {
            finish()
        }
    }

    private func skip() {
        if step.skipFinishesOnboarding {
            finish(skippingMeasurements: true)
        } else if let next = draft.flow.next(after: step) {
            go(to: next, backwards: false)
        }
    }

    private func designInstead() {
        draft.faceSource = .custom
        go(to: .faceCustomiser, backwards: false)
    }

    private func finish(skippingMeasurements: Bool = false) {
        guard !finished else { return }
        var photoID: UUID?
        if !skippingMeasurements, draft.faceSource == .selfie, let data = draft.selfieData {
            photoID = try? imageStore.save(data)
        }
        if let profile = draft.makeProfile(skippingMeasurements: skippingMeasurements, selfiePhotoID: photoID) {
            finished = true
            modelContext.insert(profile)
        }
    }
}

#Preview("Welcome", traits: .sampleData) {
    OnboardingView()
}

#Preview("Avatar choice", traits: .sampleData) {
    OnboardingView(initialStep: .avatarChoice)
}

#Preview("Region", traits: .sampleData) {
    OnboardingView(initialStep: .region)
}
