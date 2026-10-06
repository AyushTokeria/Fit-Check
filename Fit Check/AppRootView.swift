import SwiftData
import SwiftUI

struct AppRootView: View {
    @Query private var profiles: [BodyProfile]

    var body: some View {
        ZStack {
            if profiles.isEmpty {
                OnboardingView()
                    .transition(.opacity)
            } else {
                RootTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 1.0), value: profiles.isEmpty)
        .environment(\.spelling, Spelling(region: profiles.first?.region))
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
