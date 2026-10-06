import Foundation
import Testing
@testable import Fit_Check

struct SpellingTests {

    private let uk = Spelling(variant: .uk)
    private let us = Spelling(variant: .us)

    @Test func theWordsThatDifferUseTheRightSpelling() {
        #expect(uk.colour == "colour" && us.colour == "color")
        #expect(uk.grey == "Grey" && us.grey == "Gray")
        #expect(uk.personalization == "personalisation" && us.personalization == "personalization")
        #expect(uk.personalized == "personalised" && us.personalized == "personalized")
    }

    @Test func theRegionChoosesTheSpelling() {
        #expect(Spelling(region: .uk) == uk)
        #expect(Spelling(region: .us) == us)
    }

    @Test func theRegionBeatsTheDeviceLocale() {
        #expect(Spelling(region: .us, locale: Locale(identifier: "en_GB")) == us)
        #expect(Spelling(region: .uk, locale: Locale(identifier: "en_US")) == uk)
    }

    @Test func withoutARegionTheDeviceLocaleDecides() {
        #expect(Spelling(region: nil, locale: Locale(identifier: "en_GB")) == uk)
        #expect(Spelling(region: nil, locale: Locale(identifier: "en_US")) == us)
        #expect(Spelling(region: nil, locale: Locale(identifier: "fr_FR")) == us)
    }

    @Test func colourControlsAreSpelledForTheRegion() {
        #expect(FaceControl.hairColour.title(for: uk) == "Hair colour")
        #expect(FaceControl.hairColour.title(for: us) == "Hair color")
        #expect(FaceControl.eyeColour.title(for: us) == "Eye color")
        #expect(FaceControl.eyebrowColour.title(for: uk) == "Eyebrow colour")
        #expect(FaceControl.faceShape.title(for: uk) == FaceControl.faceShape.title(for: us))
    }

    @Test func greyOptionsAreSpelledForTheRegion() {
        #expect(HairColour.grey.displayName(for: uk) == "Grey")
        #expect(HairColour.grey.displayName(for: us) == "Gray")
        #expect(EyeColour.grey.displayName(for: us) == "Gray")
        #expect(HairColour.brown.displayName(for: us) == HairColour.brown.displayName(for: uk))
        #expect(FaceShape.round.displayName(for: us) == "Round")
    }

    @Test func everyControlHasADistinctTitleInBothSpellings() {
        for spelling in [uk, us] {
            let titles = FaceControl.allCases.map { $0.title(for: spelling) }
            #expect(Set(titles).count == titles.count)
        }
    }

}
