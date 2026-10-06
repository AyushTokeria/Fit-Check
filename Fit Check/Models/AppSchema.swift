import Foundation
import SwiftData

enum AppSchema {
    static let models: [any PersistentModel.Type] = [
        BodyProfile.self,
    ]

    static func makeContainer(inMemory: Bool = false, storeURL: URL? = nil) -> ModelContainer {
        let schema = Schema(models)
        let configuration = if let storeURL {
            ModelConfiguration(schema: schema, url: storeURL)
        } else {
            ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        }
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    static func deleteAllData(in context: ModelContext) throws {
        for model in models {
            try deleteAll(of: model, in: context)
        }
        try context.save()
    }

    private static func deleteAll<T: PersistentModel>(of type: T.Type, in context: ModelContext) throws {
        try context.delete(model: type)
    }
}
