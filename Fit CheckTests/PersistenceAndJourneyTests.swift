import Foundation
import SwiftData
import Testing
@testable import Fit_Check

@MainActor
struct PersistenceTests {

    private func temporaryStoreURL() -> URL {
        FileManager.default.temporaryDirectory
            .appending(path: "FitCheckStore-\(UUID().uuidString)", directoryHint: .isDirectory)
            .appending(path: "test.store")
    }

    @Test func aProfileSurvivesClosingAndReopeningTheStoreOnDisk() throws {
        let url = temporaryStoreURL()
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

        let photoID = UUID()
        var look = FaceCustomisation()
        look.hairStyle = .curly
        look.eyeColour = .green
        do {
            let container = AppSchema.makeContainer(storeURL: url)
            let profile = BodyProfile.sample(bodyType: .fem, region: .us)
            profile.updateBraSize(BraSize(band: 36, cup: "DD", system: .us))
            profile.updateFaceCustomisation(look)
            profile.updateSkinTone(SkinTone.all[6])
            profile.facePhotoID = photoID
            container.mainContext.insert(profile)
            try container.mainContext.save()
        }

        let reopened = AppSchema.makeContainer(storeURL: url)
        let profiles = try reopened.mainContext.fetch(FetchDescriptor<BodyProfile>())
        let loaded = try #require(profiles.first)
        #expect(profiles.count == 1)
        #expect(loaded.region == .us)
        #expect(loaded.bodyType == .fem)
        #expect(loaded.heightCm == 178)
        #expect(loaded.weightKg == 72)
        #expect(loaded.hasBodyMeasurements)
        #expect(loaded.braSize == BraSize(band: 36, cup: "DD", system: .us))
        #expect(loaded.faceSource == .custom)
        #expect(loaded.faceCustomisation == look)
        #expect(loaded.skinTone.id == "tone7")
    }

    @Test func aProfileWithoutMeasurementsAlsoSurvives() throws {
        let url = temporaryStoreURL()
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

        do {
            let container = AppSchema.makeContainer(storeURL: url)
            container.mainContext.insert(BodyProfile(region: .uk, bodyType: .masc, heightCm: 181, weightKg: 80))
            try container.mainContext.save()
        }

        let reopened = AppSchema.makeContainer(storeURL: url)
        let loaded = try #require(try reopened.mainContext.fetch(FetchDescriptor<BodyProfile>()).first)
        #expect(loaded.heightCm == 181)
        #expect(!loaded.hasBodyMeasurements)
        #expect(loaded.faceSource == nil)
        #expect(loaded.skinToneID == nil)
    }

    @Test func deletingAllDataSticksAfterReopening() throws {
        let url = temporaryStoreURL()
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

        do {
            let container = AppSchema.makeContainer(storeURL: url)
            container.mainContext.insert(BodyProfile.sample())
            try container.mainContext.save()
            try AppSchema.deleteAllData(in: container.mainContext)
        }

        let reopened = AppSchema.makeContainer(storeURL: url)
        #expect(try reopened.mainContext.fetchCount(FetchDescriptor<BodyProfile>()) == 0)
    }

}

@MainActor
struct OnboardingJourneyTests {

    private func answeredDraft(_ source: FaceSource?) -> OnboardingDraft {
        let draft = OnboardingDraft()
        draft.region = .uk
        draft.bodyType = .fem
        draft.heightWholeCm = 168
        draft.weightWholeKg = 62
        draft.inputs = [
            .shoulders: "40", .chest: "90", .waist: "70", .hips: "96",
            .torsoLength: "44", .inseam: "76", .thigh: "55",
        ]
        draft.fitPreference = .relaxed
        draft.faceSource = source
        if source == .selfie {
            draft.selfieData = Data([1, 2, 3])
        }
        draft.skinTone = SkinTone.all[4]
        return draft
    }

    private func walk(_ draft: OnboardingDraft) -> [OnboardingStep] {
        var visited = [OnboardingStep.welcome]
        while let current = visited.last {
            #expect(draft.canAdvance(from: current), "stuck on \(current)")
            guard let next = draft.flow.next(after: current) else { break }
            visited.append(next)
        }
        return visited
    }

    @Test func aFullyAnsweredSelfieJourneyReachesTheFinale() {
        let visited = walk(answeredDraft(.selfie))
        #expect(visited.last == .finale)
        #expect(visited.contains(.selfie))
        #expect(!visited.contains(.faceCustomiser))
    }

    @Test func aFullyAnsweredDesignJourneyReachesTheFinale() {
        let visited = walk(answeredDraft(.custom))
        #expect(visited.last == .finale)
        #expect(visited.contains(.faceCustomiser))
        #expect(!visited.contains(.selfie))
    }

    @Test func theSelfieJourneyEndsInAProfileWithThePhotoAndSkinTone() throws {
        let id = UUID()
        let profile = try #require(answeredDraft(.selfie).makeProfile(selfiePhotoID: id))
        #expect(profile.faceSource == .selfie)
        #expect(profile.facePhotoID == id)
        #expect(profile.skinToneID == "tone5")
        #expect(profile.region == .uk && profile.bodyType == .fem)
        #expect(profile.heightCm == 168 && profile.weightKg == 62)
        #expect(profile.fitPreference == .relaxed)
        #expect(profile.hasBodyMeasurements)
    }

    @Test func theDesignJourneyEndsInAProfileWithTheLookAndSkinTone() throws {
        let draft = answeredDraft(.custom)
        draft.face.hairColour = .blonde
        let profile = try #require(draft.makeProfile())
        #expect(profile.faceSource == .custom)
        #expect(profile.faceCustomisation?.hairColour == .blonde)
        #expect(profile.skinToneID == "tone5")
        #expect(profile.facePhotoID == nil)
        #expect(profile.avatarAppearance.face.hairColour == .blonde)
    }

    @Test func skippingMeasurementsEndsTheJourneyEarlyWithNoAvatar() throws {
        let draft = OnboardingDraft()
        draft.region = .us
        draft.bodyType = .masc
        #expect(!draft.canAdvance(from: .measurements))
        #expect(OnboardingStep.measurements.skipFinishesOnboarding)
        let profile = try #require(draft.makeProfile(skippingMeasurements: true))
        #expect(!profile.hasBodyMeasurements)
        #expect(profile.faceSource == nil)
        #expect(profile.skinToneID == nil)
    }

    @Test func missingMeasurementsBlockTheJourneyAtThatStep() {
        let draft = answeredDraft(.custom)
        draft.inputs[.hips] = ""
        #expect(!draft.canAdvance(from: .measurements))
    }

    @Test func changingYourMindAboutTheFaceSwitchesBranchesWithoutLosingTheRest() throws {
        let draft = answeredDraft(.selfie)
        #expect(draft.flow.next(after: .faceChoice) == .selfie)
        draft.faceSource = .custom
        #expect(draft.flow.next(after: .faceChoice) == .faceCustomiser)
        #expect(draft.flow.previous(before: .skinTone) == .faceCustomiser)
        let profile = try #require(draft.makeProfile(selfiePhotoID: UUID()))
        #expect(profile.faceSource == .custom)
        #expect(profile.facePhotoID == nil)
        #expect(profile.heightCm == 168)
    }

    @Test func everyStepOnBothBranchesHasAWayForward() {
        for source in FaceSource.allCases {
            let draft = answeredDraft(source)
            for step in draft.flow.steps where step != .finale {
                #expect(draft.flow.next(after: step) != nil)
                #expect(draft.canAdvance(from: step))
            }
        }
    }

}
