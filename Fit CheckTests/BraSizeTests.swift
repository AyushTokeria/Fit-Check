import SwiftData
import Testing
@testable import Fit_Check

struct BraSizeTests {

    @Test func ukCupsConvertToUS() throws {
        let expected = [
            "A": "A", "D": "D", "DD": "DD", "E": "DDD",
            "F": "G", "FF": "H", "G": "I", "GG": "J", "H": "K",
        ]
        for (uk, us) in expected {
            let converted = try #require(BraSize(band: 34, cup: uk, system: .uk).converted(to: .us))
            #expect(converted == BraSize(band: 34, cup: us, system: .us))
        }
    }

    @Test func usCupsConvertToUK() throws {
        let converted = try #require(BraSize(band: 36, cup: "G", system: .us).converted(to: .uk))
        #expect(converted == BraSize(band: 36, cup: "F", system: .uk))
    }

    @Test func everyCupRoundTripsThroughTheOtherSystem() throws {
        for cup in BraSize.cups(in: .uk) {
            let original = BraSize(band: 32, cup: cup, system: .uk)
            let us = try #require(original.converted(to: .us))
            #expect(us.converted(to: .uk) == original)
        }
    }

    @Test func convertingToSameSystemReturnsSelf() {
        let size = BraSize(band: 32, cup: "DD", system: .uk)
        #expect(size.converted(to: .uk) == size)
    }

    @Test func bandIsUnchangedByConversion() {
        let size = BraSize(band: 40, cup: "FF", system: .uk)
        #expect(size.converted(to: .us)?.band == 40)
    }

    @Test func invalidSizesAreRejected() {
        #expect(!BraSize(band: 34, cup: "Z", system: .uk).isValid)
        #expect(!BraSize(band: 34, cup: "DDD", system: .uk).isValid)
        #expect(!BraSize(band: 34, cup: "E", system: .us).isValid)
        #expect(!BraSize(band: 20, cup: "B", system: .uk).isValid)
        #expect(!BraSize(band: 60, cup: "B", system: .uk).isValid)
        #expect(BraSize(band: 34, cup: "DDD", system: .us).isValid)
    }

    @Test func invalidSizeDoesNotConvert() {
        #expect(BraSize(band: 34, cup: "Z", system: .uk).converted(to: .us) == nil)
    }

    @Test func labelCombinesBandAndCup() {
        #expect(BraSize(band: 34, cup: "DD", system: .uk).label == "34DD")
    }

    @Test func cupListsAreSameLength() {
        #expect(BraSize.cups(in: .uk).count == BraSize.cups(in: .us).count)
    }

}

@MainActor
struct BraSizePersistenceTests {

    @Test func braSizePersistsOnProfile() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        context.insert(BodyProfile.sample(bodyType: .fem, region: .uk))
        try context.save()

        let loaded = try #require(try context.fetch(FetchDescriptor<BodyProfile>()).first)
        #expect(loaded.braSize == BraSize(band: 34, cup: "C", system: .uk))
    }

    @Test func mascSampleHasNoBraSize() {
        #expect(BodyProfile.sample(bodyType: .masc).braSize == nil)
    }

}
