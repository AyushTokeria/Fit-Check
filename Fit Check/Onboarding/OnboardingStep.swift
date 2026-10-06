nonisolated enum OnboardingStep: Int, CaseIterable, Identifiable {
    case welcome
    case region
    case units
    case bodyType
    case height
    case weight
    case measurements
    case fitPreference
    case facePhoto
    case avatarPreview

    var id: Self { self }

    var title: String {
        switch self {
        case .welcome: "Welcome"
        case .region: "Where are you?"
        case .units: "Units"
        case .bodyType: "Body type"
        case .height: "Height"
        case .weight: "Weight"
        case .measurements: "Measurements"
        case .fitPreference: "Fit preference"
        case .facePhoto: "Face photo"
        case .avatarPreview: "Your avatar"
        }
    }

    var next: OnboardingStep? {
        OnboardingStep(rawValue: rawValue + 1)
    }

    var previous: OnboardingStep? {
        OnboardingStep(rawValue: rawValue - 1)
    }

    var isFirst: Bool { previous == nil }
    var isLast: Bool { next == nil }

    var isSkippable: Bool {
        self == .facePhoto || self == .measurements
    }

    var skipFinishesOnboarding: Bool {
        self == .measurements
    }
}
