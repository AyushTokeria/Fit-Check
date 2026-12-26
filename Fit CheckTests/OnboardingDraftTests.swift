import Foundation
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

    @Test func avatarChoiceNeedsABodyType() {
        let draft = OnboardingDraft()
        #expect(!draft.canAdvance(from: .avatarChoice))
        draft.bodyType = .fem
        #expect(draft.canAdvance(from: .avatarChoice))
    }

    @Test func answeringOneStepDoesNotUnlockTheOther() {
        let draft = OnboardingDraft()
        draft.region = .uk
        #expect(!draft.canAdvance(from: .avatarChoice))
    }

    @Test func stepsWithoutRequiredAnswersAlwaysAdvance() {
        let draft = OnboardingDraft()
        #expect(draft.canAdvance(from: .welcome))
        #expect(draft.canAdvance(from: .tagline))
        #expect(draft.canAdvance(from: .personalise))
        #expect(draft.canAdvance(from: .faceCustomiser))
        #expect(draft.canAdvance(from: .skinTone))
        #expect(draft.canAdvance(from: .ready))
        #expect(draft.canAdvance(from: .finale))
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
            .shoulders: "46", .chest: "98", .waist: "82",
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
        #expect(draft.inputs[.waist] == "32.3")
        let cm = try #require(draft.cm(for: .waist))
        #expect(abs(cm - 82) < 0.3)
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
        draft.heightWholeCm = 180
        draft.weightWholeKg = 68
        let profile = try #require(draft.makeProfile())
        #expect(profile.heightCm == 180)
        #expect(profile.weightKg == 68)
        #expect(profile.region == .uk)
        #expect(profile.bodyType == .masc)
        #expect(profile.preferredUnits == .metric)
        #expect(profile.fitPreference == .relaxed)
        #expect(profile.braSize == nil)
    }

    @Test func profileKeepsCentimetresWhenEnteredInInches() throws {
        let draft = filledDraft()
        draft.setUnits(.imperial)
        draft.heightFeet = 5
        draft.heightInches = 10
        draft.weightWholePounds = 150
        let profile = try #require(draft.makeProfile())
        #expect(abs(profile.heightCm - 177.8) < 1e-9)
        #expect(abs((profile.weightKg ?? 0) - 68.0389) < 0.001)
        #expect(profile.preferredUnits == .imperial)
    }

    @Test func heightAndWeightHaveSensibleDefaults() {
        let draft = OnboardingDraft()
        #expect(draft.heightWholeCm == 170)
        #expect(draft.weightWholeKg == 70)
        #expect(draft.canAdvance(from: .height))
        #expect(draft.canAdvance(from: .weight))
        #expect(draft.canAdvance(from: .units))
        #expect(draft.fitPreference == .regular)
        #expect(draft.canAdvance(from: .fitPreference))
    }

    @Test func heightFeetAndInchesReflectTheSameHeight() {
        let draft = OnboardingDraft()
        draft.heightWholeCm = 178
        #expect(draft.heightFeet == 5)
        #expect(draft.heightInches == 10)
    }

    @Test func changingFeetKeepsInchesWithinTheAllowedRange() {
        let draft = OnboardingDraft()
        draft.heightFeet = 5
        draft.heightInches = 11
        draft.heightFeet = 8
        #expect(draft.heightFeet == 8)
        #expect(draft.heightInches == 2)
        draft.heightFeet = 2
        #expect(draft.heightFeet == 2)
        #expect(draft.heightInches == 4)
    }

    @Test func weightKilogramsAndPoundsReflectTheSameWeight() {
        let draft = OnboardingDraft()
        draft.weightWholeKg = 70
        #expect(draft.weightWholePounds == 154)
        draft.weightWholePounds = 200
        #expect(draft.weightWholeKg == 91)
    }

    @Test func typedMeasurementsExcludeHeight() {
        #expect(!OnboardingDraft.typedKinds.contains(.height))
        #expect(OnboardingDraft.typedKinds.count == MeasurementKind.allCases.count - 1)
    }

    @Test func unitsDisplayNamesDescribeBothSystems() {
        #expect(MeasurementUnits.metric.displayName == "Metric (cm, kg)")
        #expect(MeasurementUnits.imperial.displayName == "Imperial (feet and inches, lbs)")
    }

    @Test func skippingMeasurementsKeepsEverythingElse() throws {
        let draft = OnboardingDraft()
        draft.region = .us
        draft.bodyType = .fem
        draft.fitPreference = .slim
        draft.heightWholeCm = 165
        draft.weightWholeKg = 60
        let profile = try #require(draft.makeProfile(skippingMeasurements: true))
        #expect(profile.region == .us)
        #expect(profile.bodyType == .fem)
        #expect(profile.preferredUnits == .imperial)
        #expect(profile.fitPreference == .slim)
        #expect(profile.heightCm == 165)
        #expect(profile.weightKg == 60)
        #expect(profile.shouldersCm == nil)
        #expect(profile.chestCm == nil)
        #expect(profile.waistCm == nil)
        #expect(profile.hipsCm == nil)
        #expect(profile.torsoLengthCm == nil)
        #expect(profile.inseamCm == nil)
        #expect(profile.thighCm == nil)
        #expect(!profile.hasBodyMeasurements)
    }

    @Test func skippingIgnoresMeasurementsAlreadyTyped() throws {
        let draft = filledDraft()
        draft.inputs[.waist] = "90"
        let profile = try #require(draft.makeProfile(skippingMeasurements: true))
        #expect(profile.waistCm == nil)
    }

    @Test func skippingStillNeedsRegionAndBodyType() {
        let draft = OnboardingDraft()
        #expect(draft.makeProfile(skippingMeasurements: true) == nil)
        draft.region = .uk
        #expect(draft.makeProfile(skippingMeasurements: true) == nil)
        draft.bodyType = .masc
        #expect(draft.makeProfile(skippingMeasurements: true) != nil)
    }

    @Test func notSkippingStillNeedsEveryMeasurement() {
        let draft = OnboardingDraft()
        draft.region = .uk
        draft.bodyType = .masc
        #expect(draft.makeProfile() == nil)
    }

    @Test func fullProfileHasBodyMeasurements() throws {
        let profile = try #require(filledDraft().makeProfile())
        #expect(profile.hasBodyMeasurements)
        #expect(profile.waistCm == 82)
    }

    @Test func theFaceChoiceNeedsAnAnswerAndTheSelfieNeedsAPhoto() {
        let draft = OnboardingDraft()
        #expect(!draft.canAdvance(from: .faceChoice))
        draft.faceSource = .selfie
        #expect(draft.canAdvance(from: .faceChoice))
        #expect(!draft.canAdvance(from: .selfie))
        draft.selfieData = Data([1, 2, 3])
        #expect(draft.canAdvance(from: .selfie))
    }

    @Test func theFlowFollowsTheFaceChoice() {
        let draft = OnboardingDraft()
        #expect(draft.flow.next(after: .faceChoice) == nil)
        draft.faceSource = .custom
        #expect(draft.flow.next(after: .faceChoice) == .faceCustomiser)
        draft.faceSource = .selfie
        #expect(draft.flow.next(after: .faceChoice) == .selfie)
    }

    @Test func theLookStartsWithTheDefaults() {
        let draft = OnboardingDraft()
        #expect(draft.face == FaceCustomisation())
        #expect(draft.skinTone == SkinTone.default)
        #expect(draft.faceSource == nil)
        #expect(draft.selfieData == nil)
    }

    @Test func aDesignedFaceIsSavedWithItsSkinTone() throws {
        let draft = filledDraft()
        draft.faceSource = .custom
        draft.face.hairStyle = .bun
        draft.face.eyeColour = .green
        draft.skinTone = SkinTone.all[7]
        let profile = try #require(draft.makeProfile())
        #expect(profile.faceSource == .custom)
        #expect(profile.faceCustomisation?.hairStyle == .bun)
        #expect(profile.faceCustomisation?.eyeColour == .green)
        #expect(profile.skinToneID == "tone8")
        #expect(profile.facePhotoID == nil)
    }

    @Test func aSelfieIsSavedAsItsPhotoIDWithoutACustomisation() throws {
        let draft = filledDraft()
        draft.faceSource = .selfie
        draft.skinTone = SkinTone.all[2]
        let id = UUID()
        let profile = try #require(draft.makeProfile(selfiePhotoID: id))
        #expect(profile.faceSource == .selfie)
        #expect(profile.facePhotoID == id)
        #expect(profile.faceCustomisation == nil)
        #expect(profile.skinToneID == "tone3")
    }

    @Test func aDesignedFaceIgnoresAnyPhotoID() throws {
        let draft = filledDraft()
        draft.faceSource = .custom
        let profile = try #require(draft.makeProfile(selfiePhotoID: UUID()))
        #expect(profile.facePhotoID == nil)
    }

    @Test func skippingMeasurementsSavesNoFaceOrSkinTone() throws {
        let draft = OnboardingDraft()
        draft.region = .uk
        draft.bodyType = .fem
        draft.faceSource = .custom
        draft.skinTone = SkinTone.all[5]
        let profile = try #require(draft.makeProfile(skippingMeasurements: true, selfiePhotoID: UUID()))
        #expect(profile.faceSource == nil)
        #expect(profile.faceCustomisation == nil)
        #expect(profile.facePhotoID == nil)
        #expect(profile.skinToneID == nil)
    }

    @Test func withoutAFaceChoiceNoSkinToneIsSaved() throws {
        let profile = try #require(filledDraft().makeProfile())
        #expect(profile.faceSource == nil)
        #expect(profile.skinToneID == nil)
    }

    @Test func theAvatarPreviewFollowsTheDraft() {
        let draft = OnboardingDraft()
        #expect(draft.appearance.bodyType == .masc)
        draft.bodyType = .fem
        draft.skinTone = SkinTone.all[8]
        draft.face.hairStyle = .long
        #expect(draft.appearance == AvatarAppearance(bodyType: .fem, skinTone: SkinTone.all[8], face: draft.face))
    }

    @Test func theSelfiePreviewOnlyAppliesOnTheSelfiePath() {
        let draft = OnboardingDraft()
        draft.selfieData = Data([1, 2, 3])
        draft.faceSource = .custom
        #expect(draft.selfieImage == nil)
    }

    @Test func aSelfieThatCouldNotBeStoredFallsBackToADesignedFace() throws {
        let draft = filledDraft()
        draft.faceSource = .selfie
        draft.face.hairStyle = .curly
        let profile = try #require(draft.makeProfile(selfiePhotoID: nil))
        #expect(profile.faceSource == .custom)
        #expect(profile.facePhotoID == nil)
        #expect(profile.faceCustomisation?.hairStyle == .curly)
        #expect(profile.skinToneID == draft.skinTone.id)
    }

}
