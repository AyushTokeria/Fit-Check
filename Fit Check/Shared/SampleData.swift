import SwiftData
import SwiftUI

struct SampleData: PreviewModifier {
    static func makeSharedContext() throws -> ModelContainer {
        AppSchema.makeContainer(inMemory: true)
    }

    func body(content: Content, context: ModelContainer) -> some View {
        content.modelContainer(context)
    }
}

struct SampleProfileData: PreviewModifier {
    static func makeSharedContext() throws -> ModelContainer {
        let container = AppSchema.makeContainer(inMemory: true)
        container.mainContext.insert(BodyProfile.sample())
        return container
    }

    func body(content: Content, context: ModelContainer) -> some View {
        content.modelContainer(context)
    }
}

extension PreviewTrait where T == Preview.ViewTraits {
    static var sampleData: Self { .modifier(SampleData()) }
    static var sampleProfile: Self { .modifier(SampleProfileData()) }
}
