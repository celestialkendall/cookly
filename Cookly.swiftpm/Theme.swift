import SwiftUI

enum Theme {
    static let pink = Color(red: 0.96, green: 0.62, blue: 0.70)
    static let gold = Color(red: 0.95, green: 0.75, blue: 0.40)
    static let background = Color(red: 0.11, green: 0.10, blue: 0.11)
    static let card = Color(red: 0.17, green: 0.16, blue: 0.17)
    static let chip = Color(red: 0.24, green: 0.22, blue: 0.24)

    /// Stand-in for a recipe photo until real photos are added.
    static func gradient(for recipe: Recipe) -> LinearGradient {
        let colors: [Color] = recipe.mode == .baking
            ? [Color(red: 0.50, green: 0.30, blue: 0.22), Color(red: 0.80, green: 0.48, blue: 0.45)]
            : [Color(red: 0.55, green: 0.28, blue: 0.16), Color(red: 0.85, green: 0.56, blue: 0.28)]
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Small rounded label, like "Dessert" or "Dinner".
struct Pill: View {
    let text: String
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let icon { Image(systemName: icon) }
            Text(text)
        }
        .font(.caption.weight(.medium))
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(Theme.chip, in: Capsule())
    }
}

/// Heart in a dark circle, used on recipe cards and the recipe page.
struct HeartButton: View {
    @EnvironmentObject var store: AppStore
    let recipe: Recipe
    var size: CGFloat = 18

    var body: some View {
        Button {
            store.toggleFavorite(recipe)
        } label: {
            Image(systemName: store.isFavorite(recipe) ? "heart.fill" : "heart")
                .font(.system(size: size, weight: .semibold))
                .foregroundStyle(Theme.pink)
                .padding(size * 0.5)
                .background(.black.opacity(0.4), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(store.isFavorite(recipe) ? "Remove from favorites" : "Add to favorites")
    }
}

/// Big pink button, like "Get Ideas".
struct PrimaryButtonLabel: View {
    let title: String
    let icon: String

    var body: some View {
        Label(title, systemImage: icon)
            .font(.headline)
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Theme.pink, in: Capsule())
    }
}
