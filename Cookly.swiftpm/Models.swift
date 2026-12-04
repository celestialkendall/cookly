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

final class AppStore: ObservableObject {
    // Things everyone is assumed to have, so users don't have to type them.
    static let staples: Set<String> = ["salt", "pepper", "oil", "water"]

    @Published var ingredients: [String] = [] { didSet { save() } }
    @Published var likes: [String] = [] { didSet { save() } }
    @Published var favoriteIDs: Set<String> = [] { didSet { save() } }
    @Published var mode: Mode = .cooking { didSet { save() } }

    init() {
        let d = UserDefaults.standard
        ingredients = d.stringArray(forKey: "ingredients") ?? ["chicken", "cheese", "pasta", "milk", "butter"]
        likes = d.stringArray(forKey: "likes") ?? ["pasta", "mac & cheese", "brownies"]
        favoriteIDs = Set(d.stringArray(forKey: "favorites") ?? [])
        mode = Mode(rawValue: d.string(forKey: "mode") ?? "") ?? .cooking
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(ingredients, forKey: "ingredients")
        d.set(likes, forKey: "likes")
        d.set(Array(favoriteIDs), forKey: "favorites")
        d.set(mode.rawValue, forKey: "mode")
    }

    func isFavorite(_ recipe: Recipe) -> Bool {
        favoriteIDs.contains(recipe.id)
    }

    func toggleFavorite(_ recipe: Recipe) {
        if favoriteIDs.contains(recipe.id) {
            favoriteIDs.remove(recipe.id)
        } else {
            favoriteIDs.insert(recipe.id)
        }
    }

    /// "chicken" matches "chicken breast", and "chicken breast" matches "chicken".
    func have(_ needed: String) -> Bool {
        let needed = needed.lowercased()
        if AppStore.staples.contains(needed) { return true }
        return ingredients.contains { mine in
            needed.contains(mine) || mine.contains(needed)
        }
    }

    /// Recipes for the current mode, missing at most 2 ingredients,
    /// sorted by fewest missing, then by how well they match foods you like.
    func ideas() -> [Idea] {
        Recipes.all
            .filter { $0.mode == mode }
            .map { recipe in
                let missing = recipe.requiredKeys.filter { !have($0) }
                let text = (recipe.name + " " + recipe.category).lowercased()
                let score = likes.filter { like in
                    like.split(separator: " ").contains { word in
                        word.count > 2 && text.contains(word)
                    }
                }.count
                return Idea(recipe: recipe, missing: missing, likeScore: score)
            }
            .filter { $0.missing.count <= 2 }
            .sorted {
                ($0.missing.count, -$0.likeScore) < ($1.missing.count, -$1.likeScore)
            }
    }
}
