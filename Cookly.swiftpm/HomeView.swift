import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if sizeClass == .regular {
                    HStack(alignment: .top, spacing: 24) {
                        VStack(alignment: .leading, spacing: 18) {
                            greeting
                            searchBar
                        }
                        pantryCard.frame(width: 280)
                    }
                } else {
                    greeting
                    searchBar
                    pantryCard
                }

                categoryChips
                modePicker
                recommended

                NavigationLink {
                    IdeasView()
                } label: {
                    PrimaryButtonLabel(title: "what can i make?", icon: "sparkles")
                }
                .buttonStyle(.plain)
            }
            .padding()
            .frame(maxWidth: 1000)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "good morning!" }
        if hour < 17 { return "good afternoon!" }
        return "good evening!"
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(greetingText)
                    .font(.largeTitle.bold())
                Image(systemName: "sparkle")
                    .font(.title2)
                    .foregroundStyle(Theme.gold)
            }
            Text("let's find something delicious...")
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var searchBar: some View {
        NavigationLink {
            SearchView()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                Text("search for recipes...")
                Spacer()
            }
            .foregroundStyle(.secondary)
            .padding(14)
            .background(Theme.card, in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.06)))
        }
        .buttonStyle(.plain)
    }

    private var pantryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("in your pantry:")
                .font(.subheadline.bold())
            if store.ingredients.isEmpty {
                Text("your pantry is empty")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 8) {
                    ForEach(store.ingredients.prefix(3), id: \.self) { name in
                        Text(PantryEmoji.emoji(for: name))
                            .font(.title2)
                            .frame(width: 44, height: 44)
                            .background(Theme.chip, in: RoundedRectangle(cornerRadius: 12))
                    }
                    if store.ingredients.count > 3 {
                        Text("+\(store.ingredients.count - 3)")
                            .font(.subheadline.bold())
                            .foregroundStyle(.secondary)
                            .padding(.leading, 4)
                    }
                }
            }
            Button {
                Log.info("Home: view pantry tapped")
                store.selectedTab = .pantry
            } label: {
                CapsuleLinkLabel(title: "view pantry")
            }
            .buttonStyle(.plain)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card.opacity(0.9), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.06)))
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RecipeFilter.allCases.filter { $0 != .all }) { filter in
                    NavigationLink {
                        SearchView(initialFilter: filter)
                    } label: {
                        Text(filter.rawValue)
                            .font(.subheadline)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Theme.chip, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var modePicker: some View {
        Picker("mode", selection: $store.mode) {
            ForEach(Mode.allCases) { mode in
                Label(mode.rawValue.lowercased(), systemImage: mode.icon).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }

    private var recommended: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("recommended for you")
                    .font(.title3.bold())
                Image(systemName: "sparkle")
                    .foregroundStyle(Theme.gold)
                Spacer()
                NavigationLink {
                    SearchView(initialFilter: store.mode == .baking ? .baking : .all)
                } label: {
                    HStack(spacing: 2) {
                        Text("see all")
                        Image(systemName: "chevron.right")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.recommended().prefix(8)) { recipe in
                        RecipeCard(recipe: recipe)
                    }
                }
            }
        }
    }
}

/// Picks an emoji for a pantry ingredient.
enum PantryEmoji {
    private static let map: [(String, String)] = [
        ("chocolate chip", "🍫"), ("brown sugar", "🟫"), ("cream cheese", "🧀"), ("baking powder", "🥄"),
        ("baking soda", "🥄"), ("soy sauce", "🥢"), ("breadcrumb", "🍞"), ("cinnamon", "🪵"),
        ("chicken", "🍗"), ("turkey", "🦃"), ("beef", "🥩"), ("steak", "🥩"), ("bacon", "🥓"), ("fish", "🐟"),
        ("shrimp", "🍤"), ("pasta", "🍝"), ("rice", "🍚"), ("flour", "🌾"), ("milk", "🥛"), ("cream", "🥛"),
        ("yogurt", "🥛"), ("butter", "🧈"), ("cheese", "🧀"), ("sugar", "🍬"), ("egg", "🥚"), ("garlic", "🧄"),
        ("onion", "🧅"), ("tortilla", "🫓"), ("bread", "🍞"), ("cocoa", "🍫"), ("chocolate", "🍫"),
        ("vanilla", "🌼"), ("honey", "🍯"), ("lemon", "🍋"), ("tomato", "🍅"), ("potato", "🥔"),
        ("carrot", "🥕"), ("broccoli", "🥦"), ("apple", "🍎"), ("banana", "🍌"), ("strawberr", "🍓"),
        ("blueberr", "🫐"), ("corn", "🌽"), ("pepper", "🌶️"), ("salt", "🧂"), ("oil", "🫒"), ("water", "💧")
    ]

    static func emoji(for name: String) -> String {
        let name = name.lowercased()
        return map.first { name.contains($0.0) }?.1 ?? "🥫"
    }
}
