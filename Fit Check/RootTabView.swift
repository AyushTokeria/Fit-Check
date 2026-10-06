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
            Tab("Settings", systemImage: "gearshape") {
                NavigationStack {
                    SettingsView()
                }
            }
        }
    }
}

#Preview(traits: .sampleProfile) {
    RootTabView()
}
