import Foundation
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

    @Test func cmLookupMatchesEachStoredMeasurement() {
        let profile = BodyProfile.sample()
        #expect(profile.cm(for: .height) == 178)
        #expect(profile.cm(for: .shoulders) == 46)
        #expect(profile.cm(for: .chest) == 98)
        #expect(profile.cm(for: .waist) == 82)
        #expect(profile.cm(for: .hips) == 98)
        #expect(profile.cm(for: .torsoLength) == 50)
        #expect(profile.cm(for: .inseam) == 81)
        #expect(profile.cm(for: .thigh) == 58)
    }

    @Test func cmLookupIsNilForMissingMeasurements() {
        let profile = BodyProfile(region: .uk, bodyType: .masc, heightCm: 180)
        #expect(profile.cm(for: .height) == 180)
        for kind in OnboardingDraft.typedKinds {
            #expect(profile.cm(for: kind) == nil)
        }
    }

    @Test func everyMeasurementKindHasALookup() {
        let profile = BodyProfile.sample()
        for kind in MeasurementKind.allCases {
            #expect(profile.cm(for: kind) != nil)
        }
    }

    @Test func updatingHeightStoresItAndBumpsTheTimestamp() {
        let profile = BodyProfile.sample()
        profile.updatedAt = .distantPast
        profile.updateHeight(cm: 185)
        #expect(profile.heightCm == 185)
        #expect(profile.updatedAt > .distantPast)
    }

    @Test func updatingWeightSetsAnUnsetWeight() {
        let profile = BodyProfile(region: .uk, bodyType: .masc, heightCm: 180)
        #expect(profile.weightKg == nil)
        profile.updatedAt = .distantPast
        profile.updateWeight(kg: 82)
        #expect(profile.weightKg == 82)
        #expect(profile.updatedAt > .distantPast)
    }

    @Test func updatesPersistAcrossAFetch() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let profile = BodyProfile.sample()
        context.insert(profile)
        profile.updateHeight(cm: 190)
        profile.updateWeight(kg: 90)
        try context.save()

        let loaded = try #require(try context.fetch(FetchDescriptor<BodyProfile>()).first)
        #expect(loaded.heightCm == 190)
        #expect(loaded.weightKg == 90)
    }

    @Test func setCmWritesTheRightField() {
        let profile = BodyProfile(region: .uk, bodyType: .masc, heightCm: 180)
        for (index, kind) in MeasurementKind.bodyKinds.enumerated() {
            profile.setCm(Double(50 + index), for: kind)
        }
        #expect(profile.shouldersCm == 50)
        #expect(profile.chestCm == 51)
        #expect(profile.waistCm == 52)
        #expect(profile.hipsCm == 53)
        #expect(profile.torsoLengthCm == 54)
        #expect(profile.inseamCm == 55)
        #expect(profile.thighCm == 56)
        #expect(profile.hasBodyMeasurements)
    }

    @Test func setCmWithNilClearsAMeasurementButNeverTheHeight() {
        let profile = BodyProfile.sample()
        profile.setCm(nil, for: .waist)
        #expect(profile.waistCm == nil)
        profile.setCm(nil, for: .height)
        #expect(profile.heightCm == 178)
    }

    @Test func setMeasurementsReplacesAllSevenAndBumpsTheTimestamp() {
        let profile = BodyProfile.sample()
        profile.updatedAt = .distantPast
        profile.setMeasurements([.waist: 90, .hips: 100])
        #expect(profile.waistCm == 90)
        #expect(profile.hipsCm == 100)
        #expect(profile.shouldersCm == nil)
        #expect(profile.thighCm == nil)
        #expect(profile.heightCm == 178)
        #expect(profile.updatedAt > .distantPast)
    }

    @Test func typedMeasurementsListsOnlyTheValuesThatAreSet() {
        let profile = BodyProfile(region: .uk, bodyType: .masc, heightCm: 180, waistCm: 80)
        #expect(profile.typedMeasurements[.waist] == 80)
        #expect(profile.typedMeasurements[.height] == nil)
        #expect(profile.typedMeasurements[.hips] == nil)
        #expect(BodyProfile.sample().typedMeasurements.count == 7)
    }

    @Test func updatingBraSizeStoresItAndBumpsTheTimestamp() {
        let profile = BodyProfile(region: .uk, bodyType: .masc, heightCm: 180)
        profile.updatedAt = .distantPast
        profile.updateBraSize(BraSize(band: 34, cup: "C", system: .uk))
        #expect(profile.braSize == BraSize(band: 34, cup: "C", system: .uk))
        #expect(profile.updatedAt > .distantPast)
    }

    @Test func removingTheBraSizeClearsIt() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        let profile = BodyProfile.sample(bodyType: .fem)
        context.insert(profile)
        #expect(profile.braSize != nil)
        profile.updateBraSize(nil)
        try context.save()

        let loaded = try #require(try context.fetch(FetchDescriptor<BodyProfile>()).first)
        #expect(loaded.braSize == nil)
    }

}
