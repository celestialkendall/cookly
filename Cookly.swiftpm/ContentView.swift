import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label("Home", systemImage: "house") }
            NavigationStack { PantryView() }
                .tabItem { Label("Pantry", systemImage: "archivebox") }
            NavigationStack { FavoritesView() }
                .tabItem { Label("Favorites", systemImage: "heart") }
        }
    }
}

struct PantryView: View {
    var body: some View {
        ContentUnavailableView("Pantry coming soon",
                               systemImage: "archivebox",
                               description: Text("Track what you have and how much."))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Pantry")
    }
}
