import SwiftUI

enum AppTab: CaseIterable, Hashable {
    case home
    case wardrobe
    case outfits
    case settings
}

struct RootTabView: View {
    @State private var selection = AppTab.home

    var body: some View {
        TabView(selection: $selection) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                NavigationStack {
                    HomeView(showSettings: { selection = .settings })
                }
            }
            Tab("Wardrobe", systemImage: "tshirt", value: AppTab.wardrobe) {
                NavigationStack {
                    WardrobeView()
                }
            }
            Tab("Outfits", systemImage: "figure.stand", value: AppTab.outfits) {
                NavigationStack {
                    OutfitsView()
                }
            }
            Tab("Settings", systemImage: "gearshape", value: AppTab.settings) {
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
