import SwiftUI

struct IdeasView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        let ideas = store.ideas()
        let ready = ideas.filter { $0.missing.isEmpty }
        let almost = ideas.filter { !$0.missing.isEmpty }

        List {
            if ideas.isEmpty {
                Text("No \(store.mode.rawValue.lowercased()) ideas yet. Try adding more ingredients!")
                    .foregroundStyle(.secondary)
            }
            if !ready.isEmpty {
                Section("You can make this now") {
                    ForEach(ready) { RecipeRow(recipe: $0.recipe, missing: []) }
                }
            }
            if !almost.isEmpty {
                Section("Almost there") {
                    ForEach(almost) { RecipeRow(recipe: $0.recipe, missing: $0.missing) }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("\(store.mode.rawValue) Ideas")
    }
}

struct RecipeRow: View {
    @EnvironmentObject var store: AppStore
    let recipe: Recipe
    var missing: [String] = []

    var body: some View {
        NavigationLink {
            RecipeDetailView(recipe: recipe)
        } label: {
            HStack(spacing: 12) {
                Text(recipe.emoji)
                    .font(.largeTitle)
                    .frame(width: 56, height: 56)
                    .background(Theme.chip, in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.name).font(.headline)
                    HStack(spacing: 10) {
                        Label("\(recipe.minutes) min", systemImage: "clock")
                        Text(recipe.category)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    if !missing.isEmpty {
                        Text("Need: " + missing.joined(separator: ", "))
                            .font(.caption)
                            .foregroundStyle(Theme.pink)
                    }
                }
                Spacer()
                Image(systemName: store.favoriteIDs.contains(recipe.id) ? "heart.fill" : "heart")
                    .foregroundStyle(Theme.pink)
            }
        }
        .listRowBackground(Theme.card)
    }
}

struct RecipeDetailView: View {
    @EnvironmentObject var store: AppStore
    let recipe: Recipe

    var body: some View {
        List {
            Section {
                HStack {
                    Text(recipe.emoji).font(.system(size: 56))
                    VStack(alignment: .leading) {
                        Text(recipe.name).font(.title2.bold())
                        Label("\(recipe.minutes) min · \(recipe.category)", systemImage: "clock")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Section("Ingredients") {
                ForEach(recipe.ingredients, id: \.self) { Text($0.capitalized) }
            }
            Section("Steps") {
                ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top) {
                        Text("\(index + 1).").bold().foregroundStyle(Theme.pink)
                        Text(step)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button {
                store.toggleFavorite(recipe)
            } label: {
                Image(systemName: store.favoriteIDs.contains(recipe.id) ? "heart.fill" : "heart")
            }
            .accessibilityLabel("Favorite")
        }
    }
}

struct FavoritesView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        let favorites = Recipes.all.filter { store.favoriteIDs.contains($0.id) }
        Group {
            if favorites.isEmpty {
                ContentUnavailableView("No favorites yet",
                                       systemImage: "heart",
                                       description: Text("Tap the heart on a recipe to save it here."))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.background)
            } else {
                List(favorites) { RecipeRow(recipe: $0) }
                    .scrollContentBackground(.hidden)
                    .background(Theme.background)
            }
        }
        .navigationTitle("Favorites")
    }
}
