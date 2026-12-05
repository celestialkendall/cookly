import SwiftUI

/// Card used in "recommended for you", styled like the mockup.
struct RecipeCard: View {
    let recipe: Recipe

    var body: some View {
        ZStack(alignment: .topTrailing) {
            NavigationLink {
                RecipeDetailView(recipe: recipe)
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    RecipeImage(recipe: recipe, emojiSize: 54)
                        .frame(height: 120)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(recipe.name.lowercased())
                            .font(.subheadline.bold())
                            .lineLimit(2, reservesSpace: true)
                            .multilineTextAlignment(.leading)
                        Label(recipe.totalTime, systemImage: "clock")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                }
                .frame(width: 180)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.06)))
            }
            .buttonStyle(.plain)

            HeartButton(recipe: recipe, size: 14)
                .padding(8)
        }
    }
}

/// Row used in search, favorites and ideas lists.
struct RecipeRow: View {
    @EnvironmentObject var store: AppStore
    let recipe: Recipe
    var missing: [String] = []

    var body: some View {
        HStack(spacing: 12) {
            NavigationLink {
                RecipeDetailView(recipe: recipe)
            } label: {
                HStack(spacing: 12) {
                    RecipeImage(recipe: recipe, emojiSize: 34)
                        .frame(width: 76, height: 76)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 6) {
                        Text(recipe.name.lowercased())
                            .font(.headline)
                            .multilineTextAlignment(.leading)
                        Label(recipe.totalTime, systemImage: "clock")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if !missing.isEmpty {
                            Text("need: " + missing.joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                store.toggleFavorite(recipe)
            } label: {
                Image(systemName: store.isFavorite(recipe) ? "heart.fill" : "heart")
                    .foregroundStyle(Theme.accent)
                    .padding(8)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Favorite")
        }
        .padding(10)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
    }
}
