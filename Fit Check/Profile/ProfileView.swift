import SwiftUI

struct ProfileView: View {
    var body: some View {
        ContentUnavailableView(
            "No profile yet",
            systemImage: "person.crop.circle",
            description: Text("Your measurements and preferences will appear here.")
        )
        .navigationTitle("Profile")
    }
}

#Preview(traits: .sampleData) {
    NavigationStack {
        ProfileView()
    }
}
