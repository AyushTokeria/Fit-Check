import Observation

@Observable
final class OnboardingDraft {
    var region: Region?
    var bodyType: BodyType?

    func canAdvance(from step: OnboardingStep) -> Bool {
        switch step {
        case .region: region != nil
        case .bodyType: bodyType != nil
        case .welcome, .measurements, .facePhoto, .avatarPreview: true
        }
    }
}
