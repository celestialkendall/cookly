import SwiftUI

struct SearchView: View {
    @EnvironmentObject var store: AppStore
    @State private var filter: RecipeFilter
    @State private var query = ""
    @FocusState private var focused: Bool

    init(initialFilter: RecipeFilter = .all) {
        _filter = State(initialValue: initialFilter)
    }

    var body: some View {
        let results = store.search(query, filter: filter)

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                searchField
                filterChips

                if query.isEmpty && store.saveSearchHistory && !store.recentSearches.isEmpty {
                    recentSearches
                }

                Text("\(results.count) recipe\(results.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if results.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        Text("no recipes found")
                            .font(.headline)
                        Text("try another word or filter.")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(results) { recipe in
                            RecipeRow(recipe: recipe)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 800)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationTitle("search")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Log.info("Search opened (filter: \(filter.rawValue))")
            if filter == .all { focused = true }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("search recipes or ingredients", text: $query)
                .focused($focused)
                .submitLabel(.search)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onSubmit { store.recordSearch(query, filter: filter) }
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(12)
        .background(Theme.card, in: Capsule())
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RecipeFilter.allCases) { option in
                    let selected = option == filter
                    Button {
                        filter = option
                        Log.info("Search filter → \(option.rawValue)")
                    } label: {
                        Text(option.rawValue)
                            .font(.subheadline)
                            .foregroundStyle(selected ? Color.black : Color.primary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(selected ? Theme.accent : Theme.chip, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var recentSearches: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("recent")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            FlowLayout {
                ForEach(store.recentSearches, id: \.self) { term in
                    Button {
                        query = term
                        store.recordSearch(term, filter: filter)
                    } label: {
                        Label(term, systemImage: "clock.arrow.circlepath")
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Theme.chip, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

/// "What can I make?" — recipes that fit your pantry.
struct IdeasView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        let ideas = store.ideas()
        let ready = ideas.filter { $0.missing.isEmpty }
        let almost = ideas.filter { !$0.missing.isEmpty }

        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("based on your pantry and the \(store.mode.rawValue.lowercased()) mode.")
                    .foregroundStyle(.secondary)

                if ideas.isEmpty {
                    Text("no \(store.mode.rawValue.lowercased()) ideas yet. try adding more to your pantry!")
                        .foregroundStyle(.secondary)
                        .padding(.top)
                }
                if !ready.isEmpty {
                    Text("you can make this now")
                        .font(.title3.bold())
                        .padding(.top, 8)
                    ForEach(ready) { RecipeRow(recipe: $0.recipe) }
                }
                if !almost.isEmpty {
                    Text("almost there")
                        .font(.title3.bold())
                        .padding(.top, 8)
                    ForEach(almost) { RecipeRow(recipe: $0.recipe, missing: $0.missing) }
                }
            }
            .padding()
            .frame(maxWidth: 800)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationTitle("what can i make?")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Log.info("Ideas: \(ready.count) ready now, \(almost.count) almost (\(store.mode.rawValue))")
        }
    }
}

struct FavoritesView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        let favorites = Recipes.all.filter { store.isFavorite($0) }

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("favorites")
                        .font(.largeTitle.bold())
                    Text("recipes you've saved with the heart.")
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)

                if favorites.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "heart")
                            .font(.system(size: 44))
                            .foregroundStyle(Theme.accent)
                        Text("no favorites yet")
                            .font(.headline)
                        Text("tap the heart on any recipe to save it here.")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                } else {
                    ForEach(favorites) { RecipeRow(recipe: $0) }
                }
            }
            .padding()
            .frame(maxWidth: 800)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .toolbar(.hidden, for: .navigationBar)
    }
}
