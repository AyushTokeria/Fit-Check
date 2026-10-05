import Testing
@testable import Fit_Check

@MainActor
struct OnboardingDraftTests {

    @Test func regionStepNeedsARegion() {
        let draft = OnboardingDraft()
        #expect(!draft.canAdvance(from: .region))
        draft.region = .us
        #expect(draft.canAdvance(from: .region))
    }

    @Test func bodyTypeStepNeedsABodyType() {
        let draft = OnboardingDraft()
        #expect(!draft.canAdvance(from: .bodyType))
        draft.bodyType = .fem
        #expect(draft.canAdvance(from: .bodyType))
    }

    @Test func answeringOneStepDoesNotUnlockTheOther() {
        let draft = OnboardingDraft()
        draft.region = .uk
        #expect(!draft.canAdvance(from: .bodyType))
    }

    @Test func stepsWithoutRequiredAnswersAlwaysAdvance() {
        let draft = OnboardingDraft()
        #expect(draft.canAdvance(from: .welcome))
        #expect(draft.canAdvance(from: .facePhoto))
        #expect(draft.canAdvance(from: .avatarPreview))
    }

    @Test func displayNamesAreNonEmptyAndUnique() {
        let regions = Region.allCases.map(\.displayName)
        let bodyTypes = BodyType.allCases.map(\.displayName)
        #expect(regions.allSatisfy { !$0.isEmpty } && Set(regions).count == regions.count)
        #expect(bodyTypes.allSatisfy { !$0.isEmpty } && Set(bodyTypes).count == bodyTypes.count)
    }

}
