nonisolated enum OnboardingStep: Int, CaseIterable, Identifiable {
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
    case facePhoto
    case avatarPreview

    enum Navigation {
        case tapAnywhere
        case selection
        case buttons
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
        case .facePhoto: "Face photo"
        case .avatarPreview: "Your avatar"
        }
    }

    var navigation: Navigation {
        switch self {
        case .welcome, .tagline, .personalise: .tapAnywhere
        case .avatarChoice: .selection
        default: .buttons
        }
    }

    var progress: Double? {
        let first = Self.region.rawValue
        guard rawValue >= first else { return nil }
        return Double(rawValue - first + 1) / Double(Self.allCases.count - first)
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
