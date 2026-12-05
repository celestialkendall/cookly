import SwiftUI

private func rgb(_ r: Double, _ g: Double, _ b: Double) -> Color {
    Color(red: r, green: g, blue: b)
}

/// One color theme the user can pick in settings.
struct Palette: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let accent: Color
    let background: Color
    let card: Color
    let chip: Color
    let preview: [Color]

    static let darkClassic = Palette(
        id: "dark-classic", name: "dark classic", emoji: "🍪",
        accent: rgb(0.96, 0.62, 0.70), background: rgb(0.11, 0.10, 0.11),
        card: rgb(0.17, 0.16, 0.17), chip: rgb(0.24, 0.22, 0.24),
        preview: [rgb(0.20, 0.17, 0.18), rgb(0.40, 0.28, 0.25)])

    static let dreamyPink = Palette(
        id: "dreamy-pink", name: "dreamy pink", emoji: "🍒",
        accent: rgb(1.00, 0.55, 0.72), background: rgb(0.15, 0.08, 0.12),
        card: rgb(0.23, 0.12, 0.18), chip: rgb(0.32, 0.17, 0.25),
        preview: [rgb(0.85, 0.45, 0.60), rgb(0.98, 0.70, 0.62)])

    static let oceanBlue = Palette(
        id: "ocean-blue", name: "ocean blue", emoji: "🫐",
        accent: rgb(0.45, 0.70, 1.00), background: rgb(0.06, 0.09, 0.15),
        card: rgb(0.10, 0.14, 0.22), chip: rgb(0.15, 0.20, 0.30),
        preview: [rgb(0.18, 0.30, 0.60), rgb(0.35, 0.55, 0.90)])

    static let forestGreen = Palette(
        id: "forest-green", name: "forest green", emoji: "🥦",
        accent: rgb(0.55, 0.85, 0.55), background: rgb(0.06, 0.11, 0.08),
        card: rgb(0.10, 0.17, 0.12), chip: rgb(0.15, 0.24, 0.17),
        preview: [rgb(0.15, 0.28, 0.18), rgb(0.35, 0.50, 0.30)])

    static let sunsetOrange = Palette(
        id: "sunset-orange", name: "sunset orange", emoji: "🍓",
        accent: rgb(1.00, 0.60, 0.35), background: rgb(0.13, 0.08, 0.06),
        card: rgb(0.21, 0.13, 0.10), chip: rgb(0.29, 0.18, 0.14),
        preview: [rgb(0.80, 0.30, 0.20), rgb(0.98, 0.60, 0.30)])

    static let lavender = Palette(
        id: "lavender", name: "lavender", emoji: "🍇",
        accent: rgb(0.75, 0.62, 1.00), background: rgb(0.10, 0.08, 0.15),
        card: rgb(0.16, 0.13, 0.23), chip: rgb(0.23, 0.19, 0.32),
        preview: [rgb(0.40, 0.28, 0.65), rgb(0.65, 0.50, 0.90)])

    static let presets: [Palette] = [darkClassic, dreamyPink, oceanBlue, forestGreen, sunsetOrange, lavender]

    static func custom(hue: Double) -> Palette {
        let accent = Color(hue: hue, saturation: 0.45, brightness: 1.0)
        return Palette(
            id: "custom", name: "custom", emoji: "🎨",
            accent: accent, background: darkClassic.background,
            card: darkClassic.card, chip: darkClassic.chip,
            preview: [Color(hue: hue, saturation: 0.6, brightness: 0.4), accent])
    }

    static func named(_ id: String, hue: Double) -> Palette {
        if id == "custom" { return custom(hue: hue) }
        return presets.first { $0.id == id } ?? darkClassic
    }
}

/// The app's current colors. Changed from settings; the app redraws when it changes.
enum Theme {
    static var palette: Palette = .darkClassic

    static var accent: Color { palette.accent }
    static var background: Color { palette.background }
    static var card: Color { palette.card }
    static var chip: Color { palette.chip }
    static let gold = rgb(0.95, 0.75, 0.40)

    /// Stand-in for a recipe photo until real photos are added.
    static func gradient(for recipe: Recipe) -> LinearGradient {
        let colors: [Color] = recipe.mode == .baking
            ? [rgb(0.45, 0.28, 0.22), rgb(0.78, 0.50, 0.42)]
            : [rgb(0.50, 0.27, 0.16), rgb(0.85, 0.58, 0.30)]
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Recipe "photo": warm gradient with the recipe's emoji.
struct RecipeImage: View {
    let recipe: Recipe
    var emojiSize: CGFloat = 40

    var body: some View {
        Theme.gradient(for: recipe)
            .overlay(
                Text(recipe.emoji)
                    .font(.system(size: emojiSize))
                    .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
            )
    }
}

/// Small rounded label, like "dessert" or "25 min".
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
        .padding(.vertical, 5)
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
                .foregroundStyle(Theme.accent)
                .padding(size * 0.5)
                .background(.black.opacity(0.4), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(store.isFavorite(recipe) ? "Remove from favorites" : "Add to favorites")
    }
}

/// Big accent-colored button, like "get started".
struct PrimaryButtonLabel: View {
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
            Image(systemName: icon)
        }
        .font(.headline)
        .foregroundStyle(.black)
        .frame(maxWidth: .infinity)
        .padding()
        .background(Theme.accent, in: Capsule())
    }
}

/// Small capsule link, like "view pantry →".
struct CapsuleLinkLabel: View {
    let title: String

    var body: some View {
        HStack(spacing: 4) {
            Text(title)
            Image(systemName: "arrow.right")
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.black)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Theme.accent, in: Capsule())
    }
}
