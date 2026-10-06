nonisolated enum OnboardingStep: CaseIterable, Identifiable, Hashable {
    case welcome
    case tagline
    case avatarChoice
    case personalise
    case region
    case units
    case height
    case weight
    case measurements
    case fitPreference
    case faceChoice
    case selfie
    case faceCustomiser
    case skinTone
    case ready
    case finale

    enum Navigation {
        case tapAnywhere
        case selection
        case buttons
        case automatic
    }

    var id: Self { self }

    var title: String {
        switch self {
        case .welcome: "Welcome"
        case .tagline: "Tagline"
        case .avatarChoice: "Choose your avatar"
        case .personalise: "Make it personal"
        case .region: "Where are you?"
        case .units: "Units"
        case .height: "Height"
        case .weight: "Weight"
        case .measurements: "Measurements"
        case .fitPreference: "Fit preference"
        case .faceChoice: "Your face"
        case .selfie: "Take a selfie"
        case .faceCustomiser: "Design a face"
        case .skinTone: "Skin tone"
        case .ready: "Ready"
        case .finale: "Finale"
        }
    }

    var navigation: Navigation {
        switch self {
        case .welcome, .tagline, .personalise, .ready: .tapAnywhere
        case .avatarChoice, .faceChoice: .selection
        case .finale: .automatic
        default: .buttons
        }
    }

    var isSkippable: Bool {
        self == .measurements
    }

    var skipFinishesOnboarding: Bool {
        self == .measurements
    }
}

nonisolated struct OnboardingFlow: Equatable {
    var faceSource: FaceSource?

    static let progressTotal = 9

    var steps: [OnboardingStep] {
        var steps: [OnboardingStep] = [
            .welcome, .tagline, .avatarChoice, .personalise,
            .region, .units, .height, .weight, .measurements, .fitPreference,
            .faceChoice,
        ]
        switch faceSource {
        case .selfie: steps.append(.selfie)
        case .custom: steps.append(.faceCustomiser)
        case nil: return steps
        }
        steps += [.skinTone, .ready, .finale]
        return steps
    }

    func next(after step: OnboardingStep) -> OnboardingStep? {
        guard let index = steps.firstIndex(of: step), index + 1 < steps.count else { return nil }
        return steps[index + 1]
    }

    func previous(before step: OnboardingStep) -> OnboardingStep? {
        guard let index = steps.firstIndex(of: step), index > 0 else { return nil }
        return steps[index - 1]
    }

    func progress(for step: OnboardingStep) -> Double? {
        let progressSteps: [OnboardingStep] = [
            .region, .units, .height, .weight, .measurements, .fitPreference,
            .faceChoice, .selfie, .faceCustomiser, .skinTone,
        ]
        let visible = progressSteps.filter { steps.contains($0) || $0 == .faceChoice }
        guard let index = visible.firstIndex(of: step) else { return nil }
        return Double(index + 1) / Double(Self.progressTotal)
    }
}
