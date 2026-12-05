import SwiftUI

enum Mode: String, Codable, CaseIterable, Identifiable {
    case cooking = "Cooking"
    case baking = "Baking"
    var id: String { rawValue }
    var icon: String { self == .baking ? "birthday.cake" : "frying.pan" }
}

struct Ingredient: Hashable {
    /// Shown in bold, e.g. "1 cup". Can be empty.
    let amount: String
    /// Shown after the amount, e.g. "all-purpose flour".
    let name: String
    /// Used for matching against your ingredients, e.g. "flour".
    let key: String
    let optional: Bool

    init(_ amount: String, _ name: String, key: String? = nil, optional: Bool = false) {
        self.amount = amount
        self.name = name
        self.key = (key ?? name).lowercased()
        self.optional = optional
    }
}

struct IngredientGroup: Hashable {
    let title: String?
    let items: [Ingredient]
}

struct Step: Hashable {
    let text: String
    /// Shows a timer button on this step when set.
    var timerMinutes: Int? = nil
}

struct StepGroup: Hashable {
    let title: String?
    var intro: String? = nil
    let steps: [Step]
}

struct Recipe: Identifiable, Hashable {
    let id: String
    let name: String
    let mode: Mode
    let category: String
    let emoji: String
    var summary: String? = nil
    var prepTime: String? = nil
    var cookTime: String? = nil
    var cookLabel: String = "Cook"
    var totalTime: String
    var totalMinutes: Int
    var temperature: String? = nil
    var servings: String? = nil
    var ingredientGroups: [IngredientGroup]
    var stepGroups: [StepGroup]
    var notes: [String] = []

    /// Ingredient keys you need (optional ones and duplicates removed).
    var requiredKeys: [String] {
        var seen = Set<String>()
        return ingredientGroups
            .flatMap { $0.items }
            .filter { !$0.optional }
            .map { $0.key }
            .filter { seen.insert($0).inserted }
    }

    var ingredientCount: Int {
        ingredientGroups.reduce(0) { $0 + $1.items.count }
    }

    var stepCount: Int {
        stepGroups.reduce(0) { $0 + $1.steps.count }
    }

    /// Quick way to write a simple recipe with no amounts or sections.
    static func simple(id: String, name: String, mode: Mode, category: String, minutes: Int,
                       emoji: String, ingredients: [String], steps: [String]) -> Recipe {
        Recipe(id: id, name: name, mode: mode, category: category, emoji: emoji,
               cookTime: "\(minutes) min",
               totalTime: "\(minutes) min", totalMinutes: minutes,
               ingredientGroups: [IngredientGroup(title: nil, items: ingredients.map { Ingredient("", $0) })],
               stepGroups: [StepGroup(title: nil, steps: steps.map { Step(text: $0) })])
    }
}

struct Idea: Identifiable {
    let recipe: Recipe
    let missing: [String]
    let likeScore: Int
    var id: String { recipe.id }
}

enum Tab: String {
    case home, pantry, favorites, settings
}

/// Filter chips used on the home and search screens.
enum RecipeFilter: String, CaseIterable, Identifiable {
    case all = "all"
    case quick = "quick & easy"
    case breakfast = "breakfast"
    case lunch = "lunch"
    case dinner = "dinner"
    case snacks = "snacks"
    case desserts = "desserts"
    case baking = "baking"

    var id: String { rawValue }

    func matches(_ recipe: Recipe) -> Bool {
        switch self {
        case .all: return true
        case .quick: return recipe.totalMinutes <= 20
        case .breakfast: return recipe.category == "Breakfast"
        case .lunch: return recipe.category == "Lunch"
        case .dinner: return recipe.category == "Dinner"
        case .snacks: return recipe.category == "Snack"
        case .desserts: return recipe.category == "Dessert"
        case .baking: return recipe.mode == .baking
        }
    }
}

final class AppStore: ObservableObject {
    // Things everyone is assumed to have, so users don't have to type them.
    static let staples: Set<String> = ["salt", "pepper", "oil", "water"]

    // Pantry and preferences
    @Published var ingredients: [String] { didSet { save() } }
    @Published var amounts: [String: String] { didSet { save() } }
    @Published var likes: [String] { didSet { save() } }
    @Published var favoriteIDs: Set<String> { didSet { save() } }
    @Published var mealPlanIDs: Set<String> { didSet { save() } }
    @Published var mode: Mode {
        didSet { save(); Log.info("Mode switched to \(mode.rawValue)") }
    }

    // App state
    @Published var hasOnboarded: Bool { didSet { save() } }
    @Published var selectedTab: Tab = .home
    @Published var recentSearches: [String] { didSet { save() } }

    // Settings
    @Published var themeID: String {
        didSet { applyTheme(); save(); Log.info("Theme applied: \(Theme.palette.name)") }
    }
    @Published var customHue: Double { didSet { applyTheme(); save() } }
    @Published var notificationsOn: Bool {
        didSet { save(); Log.info("Setting: notifications = \(notificationsOn)") }
    }
    @Published var saveSearchHistory: Bool {
        didSet {
            if !saveSearchHistory { recentSearches = [] }
            save()
            Log.info("Setting: save search history = \(saveSearchHistory)")
        }
    }
    @Published var autoAddIngredients: Bool {
        didSet { save(); Log.info("Setting: auto-add ingredients = \(autoAddIngredients)") }
    }

    /// Changes whenever the theme does, so the app can redraw in the new colors.
    var themeKey: String { "\(themeID)-\(customHue)" }

    init() {
        let d = UserDefaults.standard
        ingredients = d.stringArray(forKey: "ingredients") ?? ["chicken", "pasta", "flour", "milk", "butter", "cheese", "sugar", "eggs"]
        amounts = d.dictionary(forKey: "amounts") as? [String: String] ?? [:]
        likes = d.stringArray(forKey: "likes") ?? ["pasta", "mac & cheese", "brownies"]
        favoriteIDs = Set(d.stringArray(forKey: "favorites") ?? [])
        mealPlanIDs = Set(d.stringArray(forKey: "mealPlan") ?? [])
        mode = Mode(rawValue: d.string(forKey: "mode") ?? "") ?? .cooking
        hasOnboarded = d.bool(forKey: "hasOnboarded")
        recentSearches = d.stringArray(forKey: "recentSearches") ?? []
        themeID = d.string(forKey: "themeID") ?? Palette.darkClassic.id
        customHue = d.object(forKey: "customHue") as? Double ?? 0.92
        notificationsOn = d.object(forKey: "notifications") as? Bool ?? true
        saveSearchHistory = d.object(forKey: "saveSearchHistory") as? Bool ?? true
        autoAddIngredients = d.bool(forKey: "autoAddIngredients")
        applyTheme()

        Log.info("Cookly launched")
        Log.info("Pantry: \(ingredients.count) items · favorites: \(favoriteIDs.count) · theme: \(Theme.palette.name) · mode: \(mode.rawValue)")
        Log.info("Recipes loaded: \(Recipes.all.count)")
        if !hasOnboarded { Log.info("Showing welcome screen (first launch or logged out)") }
    }

    private func applyTheme() {
        Theme.palette = Palette.named(themeID, hue: customHue)
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(ingredients, forKey: "ingredients")
        d.set(amounts, forKey: "amounts")
        d.set(likes, forKey: "likes")
        d.set(Array(favoriteIDs), forKey: "favorites")
        d.set(Array(mealPlanIDs), forKey: "mealPlan")
        d.set(mode.rawValue, forKey: "mode")
        d.set(hasOnboarded, forKey: "hasOnboarded")
        d.set(recentSearches, forKey: "recentSearches")
        d.set(themeID, forKey: "themeID")
        d.set(customHue, forKey: "customHue")
        d.set(notificationsOn, forKey: "notifications")
        d.set(saveSearchHistory, forKey: "saveSearchHistory")
        d.set(autoAddIngredients, forKey: "autoAddIngredients")
    }

    // MARK: - Account

    func finishOnboarding(_ how: String) {
        hasOnboarded = true
        Log.info("Welcome finished: \(how)")
    }

    func logOut() {
        hasOnboarded = false
        selectedTab = .home
        Log.info("Logged out, back to welcome screen")
    }

    // MARK: - Pantry

    /// Adds one or more comma-separated ingredients, with an optional amount.
    func addIngredients(_ text: String, amount: String = "") {
        let amount = amount.trimmingCharacters(in: .whitespaces)
        var added: [String] = []
        for part in text.split(separator: ",") {
            let name = part.trimmingCharacters(in: .whitespaces).lowercased()
            guard !name.isEmpty else { continue }
            if !ingredients.contains(name) {
                ingredients.append(name)
                added.append(name)
            }
            if !amount.isEmpty { amounts[name] = amount }
        }
        if added.isEmpty {
            Log.info("Pantry: nothing new to add from \"\(text)\"")
        } else {
            Log.info("Pantry: added \(added.joined(separator: ", "))\(amount.isEmpty ? "" : " (\(amount))") · now \(ingredients.count) items")
        }
    }

    func removeIngredient(_ name: String) {
        ingredients.removeAll { $0 == name }
        amounts[name] = nil
        Log.info("Pantry: removed \(name) · now \(ingredients.count) items")
    }

    func addLike(_ text: String) {
        for part in text.split(separator: ",") {
            let like = part.trimmingCharacters(in: .whitespaces).lowercased()
            if !like.isEmpty && !likes.contains(like) {
                likes.append(like)
                Log.info("Foods you like: added \(like)")
            }
        }
    }

    func removeLike(_ like: String) {
        likes.removeAll { $0 == like }
        Log.info("Foods you like: removed \(like)")
    }

    // MARK: - Favorites and meal plan

    func isFavorite(_ recipe: Recipe) -> Bool {
        favoriteIDs.contains(recipe.id)
    }

    func toggleFavorite(_ recipe: Recipe) {
        if favoriteIDs.contains(recipe.id) {
            favoriteIDs.remove(recipe.id)
            Log.info("Favorites: removed \(recipe.name)")
        } else {
            favoriteIDs.insert(recipe.id)
            Log.info("Favorites: added \(recipe.name)")
        }
    }

    func toggleMealPlan(_ recipe: Recipe) {
        if mealPlanIDs.contains(recipe.id) {
            mealPlanIDs.remove(recipe.id)
            Log.info("Meal plan: removed \(recipe.name)")
        } else {
            mealPlanIDs.insert(recipe.id)
            Log.info("Meal plan: added \(recipe.name) · \(mealPlanIDs.count) planned")
        }
    }

    // MARK: - Matching and search

    /// "chicken" matches "chicken breast", and "chicken breast" matches "chicken".
    func have(_ needed: String) -> Bool {
        let needed = needed.lowercased()
        if AppStore.staples.contains(needed) { return true }
        return ingredients.contains { mine in
            needed.contains(mine) || mine.contains(needed)
        }
    }

    private func idea(for recipe: Recipe) -> Idea {
        let missing = recipe.requiredKeys.filter { !have($0) }
        let text = (recipe.name + " " + recipe.category).lowercased()
        let score = likes.filter { like in
            like.split(separator: " ").contains { word in
                word.count > 2 && text.contains(word)
            }
        }.count
        return Idea(recipe: recipe, missing: missing, likeScore: score)
    }

    /// Recipes for the current mode, missing at most 2 ingredients,
    /// sorted by fewest missing, then by how well they match foods you like.
    func ideas() -> [Idea] {
        Recipes.all
            .filter { $0.mode == mode }
            .map(idea(for:))
            .filter { $0.missing.count <= 2 }
            .sorted { ($0.missing.count, -$0.likeScore) < ($1.missing.count, -$1.likeScore) }
    }

    /// Recipes for the current mode, best match with foods you like first.
    func recommended() -> [Recipe] {
        Recipes.all
            .filter { $0.mode == mode }
            .map(idea(for:))
            .sorted { (-$0.likeScore, $0.missing.count) < (-$1.likeScore, $1.missing.count) }
            .map { $0.recipe }
    }

    func search(_ query: String, filter: RecipeFilter) -> [Recipe] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        return Recipes.all.filter { recipe in
            guard filter.matches(recipe) else { return false }
            if q.isEmpty { return true }
            if recipe.name.lowercased().contains(q) || recipe.category.lowercased().contains(q) { return true }
            return recipe.ingredientGroups.flatMap { $0.items }.contains {
                $0.key.contains(q) || $0.name.lowercased().contains(q)
            }
        }
    }

    func recordSearch(_ query: String, filter: RecipeFilter) {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return }
        Log.info("Search \"\(q)\" (filter: \(filter.rawValue)) → \(search(q, filter: filter).count) results")
        if saveSearchHistory {
            recentSearches.removeAll { $0 == q }
            recentSearches.insert(q, at: 0)
            recentSearches = Array(recentSearches.prefix(6))
        }
    }
}
