import SwiftData
import Testing
@testable import Fit_Check

@MainActor
struct BodyProfileTests {

    @Test func unitsDefaultFromRegion() {
        #expect(Region.uk.defaultUnits == .metric)
        #expect(Region.us.defaultUnits == .imperial)

        #expect(BodyProfile.sample(region: .uk).preferredUnits == .metric)
        #expect(BodyProfile.sample(region: .us).preferredUnits == .imperial)
    }

    @Test func explicitUnitsOverrideRegionDefault() {
        let profile = BodyProfile(
            region: .us,
            bodyType: .fem,
            preferredUnits: .metric,
            heightCm: 165,
            shouldersCm: 40,
            chestCm: 90,
            waistCm: 70,
            hipsCm: 95,
            torsoLengthCm: 44,
            inseamCm: 76,
            thighCm: 55
        )
        #expect(profile.preferredUnits == .metric)
    }

    @Test func persistsAndReloads() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let original = BodyProfile.sample(bodyType: .fem, region: .us)
        context.insert(original)
        try context.save()

        let loaded = try context.fetch(FetchDescriptor<BodyProfile>())
        #expect(loaded.count == 1)
        #expect(loaded.first?.id == original.id)
        #expect(loaded.first?.bodyType == .fem)
        #expect(loaded.first?.region == .us)
        #expect(loaded.first?.fitPreference == .regular)
        #expect(loaded.first?.heightCm == 178)
    }

    @Test func sampleProfileHasAllBodyMeasurements() {
        #expect(BodyProfile.sample().hasBodyMeasurements)
    }

    @Test func profileWithAMissingMeasurementIsIncomplete() {
        let profile = BodyProfile.sample()
        profile.hipsCm = nil
        #expect(!profile.hasBodyMeasurements)
    }

    @Test func profileWithoutMeasurementsPersistsAndReloads() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        context.insert(BodyProfile(region: .uk, bodyType: .masc, heightCm: 180, weightKg: 75))
        try context.save()

        let loaded = try #require(try context.fetch(FetchDescriptor<BodyProfile>()).first)
        #expect(loaded.heightCm == 180)
        #expect(loaded.weightKg == 75)
        #expect(loaded.waistCm == nil)
        #expect(!loaded.hasBodyMeasurements)
    }

}
