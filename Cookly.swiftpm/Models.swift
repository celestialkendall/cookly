import SwiftUI

enum Mode: String, Codable, CaseIterable, Identifiable {
    case cooking = "Cooking"
    case baking = "Baking"
    var id: String { rawValue }
}

struct Recipe: Identifiable, Hashable {
    let id: String
    let name: String
    let mode: Mode
    let category: String
    let minutes: Int
    let emoji: String
    let ingredients: [String]
    let steps: [String]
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

    private var loading = true

    init() {
        let d = UserDefaults.standard
        ingredients = d.stringArray(forKey: "ingredients") ?? ["chicken", "cheese", "pasta", "milk", "butter"]
        likes = d.stringArray(forKey: "likes") ?? ["pasta", "mac & cheese", "brownies"]
        favoriteIDs = Set(d.stringArray(forKey: "favorites") ?? [])
        mode = Mode(rawValue: d.string(forKey: "mode") ?? "") ?? .cooking
        loading = false
    }

    private func save() {
        guard !loading else { return }
        let d = UserDefaults.standard
        d.set(ingredients, forKey: "ingredients")
        d.set(likes, forKey: "likes")
        d.set(Array(favoriteIDs), forKey: "favorites")
        d.set(mode.rawValue, forKey: "mode")
    }

    func toggleFavorite(_ recipe: Recipe) {
        if favoriteIDs.contains(recipe.id) {
            favoriteIDs.remove(recipe.id)
        } else {
            favoriteIDs.insert(recipe.id)
        }
    }

    /// "chicken" matches "chicken breast", and "chicken breast" matches "chicken".
    private func have(_ needed: String) -> Bool {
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
                let missing = recipe.ingredients.filter { !have($0) }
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
