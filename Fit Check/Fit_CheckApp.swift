import SwiftData
import SwiftUI

@main
struct Fit_CheckApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(AppSchema.makeContainer())
    }
}
