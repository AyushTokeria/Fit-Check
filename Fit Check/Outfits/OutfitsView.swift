import SwiftUI

struct OutfitsView: View {
    var body: some View {
        ContentUnavailableView(
            "No outfits yet",
            systemImage: "figure.stand",
            description: Text("Outfits you build and save will appear here.")
        )
        .navigationTitle("Outfits")
    }
}

#Preview(traits: .sampleData) {
    NavigationStack {
        OutfitsView()
    }
}
