import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            Tab("Wardrobe", systemImage: "tshirt") {
                NavigationStack {
                    WardrobeView()
                }
            }
            Tab("Outfits", systemImage: "figure.stand") {
                NavigationStack {
                    OutfitsView()
                }
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                NavigationStack {
                    ProfileView()
                }
            }
        }
    }
}

#Preview(traits: .sampleData) {
    RootTabView()
}
