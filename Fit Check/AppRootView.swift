import SwiftData
import SwiftUI

struct AppRootView: View {
    @Query private var profiles: [BodyProfile]

    var body: some View {
        if profiles.isEmpty {
            OnboardingView()
        } else {
            RootTabView()
        }
    }
}

#Preview("First launch", traits: .sampleData) {
    AppRootView()
}

#Preview("Returning user") {
    let container = AppSchema.makeContainer(inMemory: true)
    container.mainContext.insert(BodyProfile.sample())
    return AppRootView()
        .modelContainer(container)
}
