import Testing
@testable import Fit_Check

struct BraSizeEditTests {

    @Test func startsAt34BInTheRegionsSystemWhenNothingIsSet() {
        let uk = BraSizeEdit(from: nil, defaultSystem: .uk)
        #expect(uk.size == BraSize(band: 34, cup: "B", system: .uk))
        let us = BraSizeEdit(from: nil, defaultSystem: .us)
        #expect(us.size == BraSize(band: 34, cup: "B", system: .us))
    }

    @Test func startsFromAnExistingSize() {
        let existing = BraSize(band: 36, cup: "DD", system: .uk)
        let edit = BraSizeEdit(from: existing, defaultSystem: .us)
        #expect(edit.size == existing)
        #expect(edit.system == .uk)
    }

    @Test func anInvalidExistingSizeFallsBackToTheDefault() {
        let invalid = BraSize(band: 99, cup: "Z", system: .uk)
        let edit = BraSizeEdit(from: invalid, defaultSystem: .us)
        #expect(edit.size == BraSize(band: 34, cup: "B", system: .us))
    }

    @Test func changingTheSystemConvertsTheSize() {
        var edit = BraSizeEdit(from: BraSize(band: 34, cup: "FF", system: .uk), defaultSystem: .uk)
        edit.setSystem(.us)
        #expect(edit.size == BraSize(band: 34, cup: "H", system: .us))
        edit.setSystem(.uk)
        #expect(edit.size == BraSize(band: 34, cup: "FF", system: .uk))
    }

    @Test func everyCupSurvivesAUKToUSRoundTrip() {
        for cup in BraSize.cups(in: .uk) {
            var edit = BraSizeEdit(from: BraSize(band: 32, cup: cup, system: .uk), defaultSystem: .uk)
            edit.setSystem(.us)
            #expect(edit.size.isValid)
            edit.setSystem(.uk)
            #expect(edit.size == BraSize(band: 32, cup: cup, system: .uk))
        }
    }

    @Test func settingTheSameSystemChangesNothing() {
        var edit = BraSizeEdit(from: BraSize(band: 38, cup: "C", system: .us), defaultSystem: .uk)
        let before = edit
        edit.setSystem(.us)
        #expect(edit == before)
    }

    @Test func theBandIsKeptWhenTheSystemChanges() {
        var edit = BraSizeEdit(from: BraSize(band: 42, cup: "D", system: .uk), defaultSystem: .uk)
        edit.setSystem(.us)
        #expect(edit.band == 42)
    }

    @Test func anOutOfRangeCupIndexIsClamped() {
        var edit = BraSizeEdit(from: nil, defaultSystem: .uk)
        edit.cupIndex = 99
        #expect(edit.cup == edit.cups.last)
        edit.cupIndex = -3
        #expect(edit.cup == edit.cups.first)
    }

    @Test func theSizeIsAlwaysValidAcrossTheWholeWheelRange() {
        var edit = BraSizeEdit(from: nil, defaultSystem: .uk)
        for system in BraSystem.allCases {
            edit.setSystem(system)
            for band in BraSize.validBands {
                for index in edit.cups.indices {
                    edit.band = band
                    edit.cupIndex = index
                    #expect(edit.size.isValid)
                }
            }
        }
    }

    @Test func regionsMapToTheirBraSystems() {
        #expect(Region.uk.braSystem == .uk)
        #expect(Region.us.braSystem == .us)
    }

}
