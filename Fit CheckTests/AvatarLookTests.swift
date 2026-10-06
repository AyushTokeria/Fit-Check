import Foundation
import SwiftData
import Testing
@testable import Fit_Check

struct AvatarLookTests {

    private func luminance(_ hex: UInt32) -> Double {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    @Test func thereAreTenSkinTonesWithUniqueIDsNamesAndColours() {
        let tones = SkinTone.all
        #expect(tones.count == 10)
        #expect(Set(tones.map(\.id)).count == tones.count)
        #expect(Set(tones.map(\.name)).count == tones.count)
        #expect(Set(tones.map(\.hex)).count == tones.count)
        #expect(tones.allSatisfy { $0.hex <= 0xFFFFFF })
    }

    @Test func skinTonesRunFromLightToDeep() {
        let values = SkinTone.all.map { luminance($0.hex) }
        #expect(values == values.sorted(by: >))
    }

    @Test func skinToneLookupFindsKnownIDsAndRejectsOthers() {
        #expect(SkinTone.tone(id: "tone5")?.name == "Medium")
        #expect(SkinTone.tone(id: "nope") == nil)
        #expect(SkinTone.tone(id: nil) == nil)
        #expect(SkinTone.all.contains(SkinTone.default))
    }

    @Test func everyOptionListHasUniqueIDsNamesAndAValidFallback() {
        func check<T: FaceOption>(_ type: T.Type) {
            let all = Array(T.allCases)
            #expect(all.count >= 3)
            #expect(Set(all.map(\.rawValue)).count == all.count)
            #expect(Set(all.map(\.displayName)).count == all.count)
            #expect(all.allSatisfy { !$0.displayName.isEmpty })
            #expect(all.contains(T.fallback))
        }
        check(FaceShape.self)
        check(HairStyle.self)
        check(HairColour.self)
        check(EyeColour.self)
        check(EyebrowStyle.self)
        check(EyebrowPosition.self)
        check(NoseStyle.self)
        check(EarStyle.self)
    }

    @Test func colourOptionsHaveUniqueValidColours() {
        #expect(Set(HairColour.allCases.map(\.hex)).count == HairColour.allCases.count)
        #expect(Set(EyeColour.allCases.map(\.hex)).count == EyeColour.allCases.count)
        #expect(HairColour.allCases.allSatisfy { $0.hex <= 0xFFFFFF })
        #expect(EyeColour.allCases.allSatisfy { $0.hex <= 0xFFFFFF })
    }

    @Test func aNewCustomisationUsesTheFallbacks() {
        let look = FaceCustomisation()
        #expect(look.faceShape == .oval)
        #expect(look.hairStyle == .short)
        #expect(look.hairColour == .brown)
        #expect(look.eyeColour == .brown)
        #expect(look.eyebrowStyle == .straight)
        #expect(look.eyebrowPosition == .mid)
        #expect(look.eyebrowColour == .brown)
        #expect(look.noseStyle == .medium)
        #expect(look.earStyle == .medium)
    }

    @Test func aCustomisationSurvivesEncodingAndDecoding() throws {
        var look = FaceCustomisation()
        look.faceShape = .heart
        look.hairStyle = .curly
        look.hairColour = .ginger
        look.eyeColour = .green
        look.eyebrowStyle = .arched
        look.eyebrowPosition = .high
        look.eyebrowColour = .black
        look.noseStyle = .wide
        look.earStyle = .large
        let data = try JSONEncoder().encode(look)
        #expect(try JSONDecoder().decode(FaceCustomisation.self, from: data) == look)
    }

    @Test func unknownSavedOptionsFallBackInsteadOfFailing() throws {
        let json = #"{"faceShape":"hexagon","hairStyle":"mullet","hairColour":"green","eyeColour":"blue"}"#
        let look = try JSONDecoder().decode(FaceCustomisation.self, from: Data(json.utf8))
        #expect(look.faceShape == .oval)
        #expect(look.hairStyle == .short)
        #expect(look.hairColour == .brown)
        #expect(look.eyeColour == .blue)
    }

    @Test func missingSavedKeysFallBack() throws {
        let look = try JSONDecoder().decode(FaceCustomisation.self, from: Data("{}".utf8))
        #expect(look == FaceCustomisation())
    }

    @MainActor
    @Test func faceFieldsPersistOnAProfile() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let profile = BodyProfile.sample()
        var look = FaceCustomisation()
        look.hairStyle = .bun
        look.hairColour = .auburn
        look.noseStyle = .pointed
        context.insert(profile)
        profile.updateFaceCustomisation(look)
        profile.updateSkinTone(SkinTone.all[6])
        try context.save()

        let loaded = try #require(try context.fetch(FetchDescriptor<BodyProfile>()).first)
        #expect(loaded.faceSource == .custom)
        #expect(loaded.faceCustomisation == look)
        #expect(loaded.skinTone.id == "tone7")
    }

    @MainActor
    @Test func selfieChoiceStoresThePhotoID() {
        let profile = BodyProfile.sample()
        let id = UUID()
        profile.updatedAt = .distantPast
        profile.updateSelfie(photoID: id)
        #expect(profile.faceSource == .selfie)
        #expect(profile.facePhotoID == id)
        #expect(profile.updatedAt > .distantPast)
    }

    @MainActor
    @Test func aProfileWithoutASkinToneUsesTheDefault() {
        let profile = BodyProfile.sample()
        #expect(profile.skinToneID == nil)
        #expect(profile.skinTone == .default)
        profile.skinToneID = "unknown"
        #expect(profile.skinTone == .default)
    }

}
