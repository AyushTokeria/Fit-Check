import SwiftData
import Testing
@testable import Fit_Check

@MainActor
struct AppSchemaTests {

    @Test func inMemoryContainerProvidesUsableContext() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        #expect(container.mainContext.hasChanges == false)
        try container.mainContext.save()
    }

    @Test func schemaRegistersEveryModel() {
        let container = AppSchema.makeContainer(inMemory: true)
        #expect(container.schema.entities.count == AppSchema.models.count)
    }

    @Test func deleteAllDataRemovesEveryProfile() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        let context = container.mainContext
        context.insert(BodyProfile.sample())
        context.insert(BodyProfile.sample(bodyType: .fem))
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<BodyProfile>()) == 2)

        try AppSchema.deleteAllData(in: context)
        #expect(try context.fetchCount(FetchDescriptor<BodyProfile>()) == 0)
    }

    @Test func deleteAllDataOnAnEmptyStoreIsFine() throws {
        let container = AppSchema.makeContainer(inMemory: true)
        try AppSchema.deleteAllData(in: container.mainContext)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<BodyProfile>()) == 0)
    }

}
