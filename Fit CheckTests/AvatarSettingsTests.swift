import Foundation
import Testing
import UIKit
@testable import Fit_Check

struct FaceEditPlanTests {

    private let photo = UUID()

    @Test func aNewSelfieIsSavedAndAnOldOneRemoved() {
        let plan = FaceEditPlan.make(source: .selfie, hasNewPhoto: true, existingPhotoID: photo)
        #expect(plan == FaceEditPlan(source: .selfie, savesNewPhoto: true, deletesExistingPhoto: true))
    }

    @Test func aFirstSelfieHasNothingToRemove() {
        let plan = FaceEditPlan.make(source: .selfie, hasNewPhoto: true, existingPhotoID: nil)
        #expect(plan == FaceEditPlan(source: .selfie, savesNewPhoto: true, deletesExistingPhoto: false))
    }

    @Test func keepingTheExistingSelfieChangesNoFiles() {
        let plan = FaceEditPlan.make(source: .selfie, hasNewPhoto: false, existingPhotoID: photo)
        #expect(plan == FaceEditPlan(source: .selfie, savesNewPhoto: false, deletesExistingPhoto: false))
    }

    @Test func theSelfieOptionCannotBeSavedWithoutAnyPhoto() {
        #expect(FaceEditPlan.make(source: .selfie, hasNewPhoto: false, existingPhotoID: nil) == nil)
    }

    @Test func switchingToADesignedFaceRemovesTheStoredSelfie() {
        let plan = FaceEditPlan.make(source: .custom, hasNewPhoto: false, existingPhotoID: photo)
        #expect(plan == FaceEditPlan(source: .custom, savesNewPhoto: false, deletesExistingPhoto: true))
    }

    @Test func aDesignedFaceWithNoStoredSelfieRemovesNothing() {
        let plan = FaceEditPlan.make(source: .custom, hasNewPhoto: false, existingPhotoID: nil)
        #expect(plan == FaceEditPlan(source: .custom, savesNewPhoto: false, deletesExistingPhoto: false))
    }

    @Test func aPendingSelfieDoesNotStopADesignedFaceFromSaving() {
        let plan = FaceEditPlan.make(source: .custom, hasNewPhoto: true, existingPhotoID: nil)
        #expect(plan?.source == .custom)
        #expect(plan?.savesNewPhoto == false)
    }

}

@MainActor
struct AvatarSettingsProfileTests {

    @Test func designingAFaceClearsTheSelfiePhotoID() {
        let profile = BodyProfile.sample()
        profile.updateSelfie(photoID: UUID())
        profile.updateFaceCustomisation(FaceCustomisation())
        #expect(profile.faceSource == .custom)
        #expect(profile.facePhotoID == nil)
    }

    @Test func aNewSelfieKeepsAnEarlierDesign() {
        let profile = BodyProfile.sample()
        var look = FaceCustomisation()
        look.hairStyle = .bun
        profile.updateFaceCustomisation(look)
        profile.updateSelfie(photoID: UUID())
        #expect(profile.faceSource == .selfie)
        #expect(profile.faceCustomisation?.hairStyle == .bun)
    }

    @Test func goingBackToTheStoredSelfieJustChangesTheSource() {
        let profile = BodyProfile.sample()
        let id = UUID()
        profile.updateSelfie(photoID: id)
        profile.faceSource = .custom
        profile.updatedAt = .distantPast
        profile.useSelfie()
        #expect(profile.faceSource == .selfie)
        #expect(profile.facePhotoID == id)
        #expect(profile.updatedAt > .distantPast)
    }

    @Test func changingTheBaseAvatarUpdatesTheBodyTypeAndTimestamp() {
        let profile = BodyProfile.sample(bodyType: .masc)
        profile.updatedAt = .distantPast
        profile.updateBodyType(.fem)
        #expect(profile.bodyType == .fem)
        #expect(profile.avatarAppearance.bodyType == .fem)
        #expect(profile.updatedAt > .distantPast)
    }

    @Test func theFaceSourcesHaveReadableNames() {
        #expect(FaceSource.selfie.displayName == "Selfie")
        #expect(FaceSource.custom.displayName == "Designed face")
    }

    @Test func theSelfieLoadsFromTheStoreOnlyWhenTheFaceIsASelfie() throws {
        let png = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
        let store = InMemoryImageStore()
        let profile = BodyProfile.sample()
        #expect(profile.loadFacePhoto(from: store) == nil)
        let id = try store.save(png)
        profile.updateSelfie(photoID: id)
        #expect(profile.loadFacePhoto(from: store) != nil)
        profile.faceSource = .custom
        #expect(profile.loadFacePhoto(from: store) == nil)
        profile.useSelfie()
        #expect(profile.loadFacePhoto(from: store) != nil)
        try store.delete(id)
        #expect(profile.loadFacePhoto(from: store) == nil)
    }

    @Test func notAnImageGivesNoPhoto() throws {
        let store = InMemoryImageStore()
        let profile = BodyProfile.sample()
        profile.updateSelfie(photoID: try store.save(Data([1, 2, 3])))
        #expect(profile.loadFacePhoto(from: store) == nil)
    }

}
