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

}
