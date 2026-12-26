import Testing
@testable import Fit_Check

struct FaceCustomiserTabTests {

    @Test func everyControlLivesOnExactlyOneTab() {
        let placed = FaceCustomiserTab.allCases.flatMap(\.controls)
        #expect(placed.count == FaceControl.allCases.count)
        #expect(Set(placed) == Set(FaceControl.allCases))
    }

    @Test func everyTabHasControls() {
        for tab in FaceCustomiserTab.allCases {
            #expect(!tab.controls.isEmpty)
        }
    }

    @Test func titlesAreNonEmptyAndUnique() {
        let tabs = FaceCustomiserTab.allCases.map(\.title)
        let controls = FaceControl.allCases.map { $0.title(for: Spelling(variant: .us)) }
        #expect(tabs.allSatisfy { !$0.isEmpty } && Set(tabs).count == tabs.count)
        #expect(controls.allSatisfy { !$0.isEmpty } && Set(controls).count == controls.count)
    }

    @Test func theTabsCoverTheFacePartsTheOwnerAskedFor() {
        let titles = FaceCustomiserTab.allCases.map(\.title)
        #expect(titles == ["Face", "Hair", "Eyes", "Brows", "Nose", "Ears"])
        #expect(FaceCustomiserTab.hair.controls == [.hairStyle, .hairColour])
        #expect(FaceCustomiserTab.brows.controls == [.eyebrowStyle, .eyebrowPosition, .eyebrowColour])
        #expect(FaceCustomiserTab.eyes.controls == [.eyeColour])
    }

    @Test func colourOptionsExposeTheirColours() {
        #expect(HairColour.allCases.allSatisfy { $0.hex <= 0xFFFFFF })
        #expect(EyeColour.allCases.allSatisfy { $0.hex <= 0xFFFFFF })
        let hairHexes: [UInt32] = HairColour.allCases.map { ($0 as any ColourFaceOption).hex }
        #expect(hairHexes == HairColour.allCases.map(\.hex))
    }

}
