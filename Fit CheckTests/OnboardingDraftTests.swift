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

    private func filledDraft() -> OnboardingDraft {
        let draft = OnboardingDraft()
        draft.region = .uk
        draft.bodyType = .masc
        let values: [MeasurementKind: String] = [
            .height: "178", .shoulders: "46", .chest: "98", .waist: "82",
            .hips: "98", .torsoLength: "50", .inseam: "81", .thigh: "58",
        ]
        draft.inputs = values
        return draft
    }

    @Test func unitsFollowRegionUntilChosen() {
        let draft = OnboardingDraft()
        #expect(draft.units == .metric)
        draft.region = .us
        #expect(draft.units == .imperial)
        draft.setUnits(.metric)
        draft.region = .uk
        draft.region = .us
        #expect(draft.units == .metric)
    }

    @Test func measurementsStepNeedsEveryValidMeasurement() {
        let draft = filledDraft()
        #expect(draft.canAdvance(from: .measurements))
        draft.inputs[.thigh] = ""
        #expect(!draft.canAdvance(from: .measurements))
        draft.inputs[.thigh] = "9999"
        #expect(!draft.canAdvance(from: .measurements))
        draft.inputs[.thigh] = "58"
        #expect(draft.canAdvance(from: .measurements))
    }

    @Test func switchingUnitsConvertsExistingEntries() throws {
        let draft = filledDraft()
        draft.setUnits(.imperial)
        #expect(draft.inputs[.height] == "70.1")
        let cm = try #require(draft.cm(for: .height))
        #expect(abs(cm - 178) < 0.3)
        draft.setUnits(.metric)
        #expect(draft.units == .metric)
        #expect(draft.measurementsComplete)
    }

    @Test func switchingUnitsLeavesInvalidEntriesAlone() {
        let draft = filledDraft()
        draft.inputs[.waist] = "abc"
        draft.setUnits(.imperial)
        #expect(draft.inputs[.waist] == "abc")
    }

    @Test func makeProfileNeedsEverythingAnswered() {
        let draft = filledDraft()
        draft.bodyType = nil
        #expect(draft.makeProfile() == nil)
        draft.bodyType = .masc
        draft.inputs[.hips] = ""
        #expect(draft.makeProfile() == nil)
        draft.region = nil
        draft.inputs[.hips] = "98"
        #expect(draft.makeProfile() == nil)
    }

    @Test func makeProfileStoresCentimetresAndChoices() throws {
        let draft = filledDraft()
        draft.fitPreference = .relaxed
        draft.setUnits(.imperial)
        draft.setUnits(.metric)
        draft.inputs[.height] = "180"
        let profile = try #require(draft.makeProfile())
        #expect(profile.heightCm == 180)
        #expect(profile.region == .uk)
        #expect(profile.bodyType == .masc)
        #expect(profile.preferredUnits == .metric)
        #expect(profile.fitPreference == .relaxed)
        #expect(profile.braSize == nil)
    }

    @Test func profileKeepsCentimetresWhenEnteredInInches() throws {
        let draft = filledDraft()
        draft.setUnits(.imperial)
        draft.inputs[.height] = "70"
        let profile = try #require(draft.makeProfile())
        #expect(abs(profile.heightCm - 177.8) < 1e-9)
        #expect(profile.preferredUnits == .imperial)
    }

}
