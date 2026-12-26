import SwiftData
import SwiftUI

struct HomeView: View {
    @Query private var profiles: [BodyProfile]
    let showSettings: () -> Void

    var body: some View {
        if let profile = profiles.first {
            AvatarFigureView(heightCm: profile.heightCm)
        } else {
            ContentUnavailableView {
                Label("No avatar yet", systemImage: "figure.stand")
            } description: {
                Text("Add your measurements and set up your face in Settings to see your avatar.")
            } actions: {
                Button("Open Settings", action: showSettings)
                    .buttonStyle(.borderedProminent)
            }
        }
    }
}

#Preview("With an avatar", traits: .sampleProfile) {
    HomeView(showSettings: {})
}

#Preview("No avatar", traits: .sampleData) {
    HomeView(showSettings: {})
}
