import SwiftUI

/// Card used in "Popular Ideas", styled like the mockup.
struct RecipeCard: View {
    let recipe: Recipe

    var body: some View {
        ZStack(alignment: .topTrailing) {
            NavigationLink {
                RecipeDetailView(recipe: recipe)
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Rectangle()
                        .fill(Theme.gradient(for: recipe))
                        .frame(height: 110)
                        .overlay(Text(recipe.emoji).font(.system(size: 54)))
                    VStack(alignment: .leading, spacing: 10) {
                        Text(recipe.name)
                            .font(.subheadline.bold())
                            .lineLimit(2, reservesSpace: true)
                            .multilineTextAlignment(.leading)
                        HStack {
                            Label(recipe.totalTime, systemImage: "clock")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Spacer(minLength: 4)
                            Text(recipe.category)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Theme.chip, in: Capsule())
                        }
                    }
                    .padding(10)
                }
                .frame(width: 175)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)

            HeartButton(recipe: recipe, size: 14)
                .padding(8)
        }
    }
}
