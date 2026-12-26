import SwiftUI

struct WardrobeView: View {
    var body: some View {
        ContentUnavailableView(
            "No clothes yet",
            systemImage: "tshirt",
            description: Text("Items you add to your wardrobe will appear here.")
        )
        .navigationTitle("Wardrobe")
    }
}

#Preview(traits: .sampleData) {
    NavigationStack {
        WardrobeView()
    }
}
