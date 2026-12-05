// Starter recipes so the app works offline. Later these can come from
// a bigger database, imports, or the AI assistant.
enum Recipes {
    static let all: [Recipe] = [churroBites] + simpleRecipes

    static let churroBites = Recipe(
        id: "churro-bites",
        name: "Oven-Baked Cinnamon Sugar Churro Bites",
        mode: .baking,
        category: "Dessert",
        emoji: "🍩",
        summary: "Soft, pastry-like churro bites baked instead of fried, then rolled in buttery cinnamon sugar.",
        prepTime: "5 min",
        cookTime: "15–20 min",
        cookLabel: "Bake",
        totalTime: "25 min",
        totalMinutes: 25,
        temperature: "400°F",
        servings: "12–16 bites",
        ingredientGroups: [
            IngredientGroup(title: "Churro Bites", items: [
                Ingredient("1 cup", "all-purpose flour", key: "flour"),
                Ingredient("1/2 cup", "water"),
                Ingredient("2 tablespoons", "butter"),
                Ingredient("1 tablespoon", "granulated sugar", key: "sugar"),
                Ingredient("1/2 teaspoon", "baking powder"),
                Ingredient("1/4 teaspoon", "salt"),
                Ingredient("1/2 teaspoon", "vanilla extract", optional: true)
            ]),
            IngredientGroup(title: "Cinnamon Sugar Coating", items: [
                Ingredient("1/4 cup", "granulated sugar", key: "sugar"),
                Ingredient("1 teaspoon", "ground cinnamon", key: "cinnamon"),
                Ingredient("2 tablespoons", "melted butter", key: "butter")
            ])
        ],
        stepGroups: [
            StepGroup(title: "Step 1: Prepare the Dough", steps: [
                Step(text: "Preheat your oven to 400°F."),
                Step(text: "Add 1/2 cup water, 2 tablespoons butter, and 1 tablespoon sugar to a small saucepan."),
                Step(text: "Heat over medium heat until the butter melts and the mixture starts simmering."),
                Step(text: "Remove the saucepan from the heat."),
                Step(text: "Add the flour, baking powder, and salt."),
                Step(text: "Stir until everything comes together into a thick dough."),
                Step(text: "Mix in vanilla extract if desired."),
                Step(text: "Let the dough cool for approximately 5 minutes.", timerMinutes: 5)
            ]),
            StepGroup(title: "Step 2: Shape the Churro Bites", steps: [
                Step(text: "Line a baking sheet with parchment paper."),
                Step(text: "Scoop small portions of dough, approximately 1 tablespoon each."),
                Step(text: "Roll them into small balls or short, thick logs."),
                Step(text: "Place them on the baking sheet with some space between each piece."),
                Step(text: "Lightly brush or dab the tops with melted butter.")
            ]),
            StepGroup(title: "Step 3: Bake", steps: [
                Step(text: "Bake at 400°F for approximately 15–20 minutes.", timerMinutes: 15),
                Step(text: "Check that the bites are lightly golden and cooked through."),
                Step(text: "If they're still doughy inside, bake for another 2–3 minutes.", timerMinutes: 3)
            ]),
            StepGroup(title: "Step 4: Prepare the Cinnamon Sugar", intro: "While the churro bites are baking:", steps: [
                Step(text: "Mix 1/4 cup granulated sugar and 1 teaspoon cinnamon in a small bowl."),
                Step(text: "Melt 2 tablespoons butter in a separate bowl.")
            ]),
            StepGroup(title: "Step 5: Coat the Churro Bites", steps: [
                Step(text: "Remove the churro bites from the oven."),
                Step(text: "Let them cool for approximately 1–2 minutes.", timerMinutes: 2),
                Step(text: "Brush or roll each bite in melted butter."),
                Step(text: "Toss them in the cinnamon sugar mixture until coated."),
                Step(text: "Serve and enjoy while warm!")
            ])
        ],
        notes: [
            "These are baked rather than traditionally fried, so they'll have a softer, more pastry-like texture.",
            "Don't skip the melted butter coating; it helps the cinnamon sugar stick.",
            "They're best enjoyed fresh and warm.",
            "No refrigeration or chilling of the dough is required."
        ]
    )

    static let simpleRecipes: [Recipe] = [
        Recipe.simple(id: "baked-mac", name: "Easy Baked Mac & Cheese", mode: .cooking, category: "Dinner", minutes: 25, emoji: "🧀",
               ingredients: ["pasta", "cheese", "milk", "butter", "flour"],
               steps: ["Boil the pasta until just tender, then drain.",
                       "Melt butter in a pot, stir in flour for 1 minute.",
                       "Whisk in milk and cook until thick.",
                       "Stir in cheese until melted, then mix in the pasta.",
                       "Bake at 375°F (190°C) for 10 minutes until bubbly."]),
        Recipe.simple(id: "onepot-mac", name: "One-Pot Mac & Cheese", mode: .cooking, category: "Dinner", minutes: 20, emoji: "🍝",
               ingredients: ["pasta", "milk", "cheese", "butter"],
               steps: ["Add pasta and milk to a pot and bring to a gentle simmer.",
                       "Stir often until the pasta is tender, about 10 minutes.",
                       "Turn off the heat and stir in butter and cheese.",
                       "Season with salt and pepper and serve."]),
        Recipe.simple(id: "alfredo", name: "Creamy Chicken Alfredo Pasta", mode: .cooking, category: "Dinner", minutes: 30, emoji: "🍗",
               ingredients: ["chicken", "pasta", "butter", "milk", "cheese", "garlic"],
               steps: ["Cook pasta and set aside.",
                       "Season chicken and cook in a pan until it reaches 165°F (74°C). Slice it.",
                       "Melt butter, add garlic for 30 seconds.",
                       "Add milk and cheese, stir until smooth and thick.",
                       "Toss in the pasta and chicken."]),
        Recipe.simple(id: "tenders", name: "Easy Chicken Tenders", mode: .cooking, category: "Dinner", minutes: 25, emoji: "🍗",
               ingredients: ["chicken", "flour", "eggs", "breadcrumbs"],
               steps: ["Cut chicken into strips and season with salt and pepper.",
                       "Coat in flour, dip in beaten eggs, then press into breadcrumbs.",
                       "Bake at 425°F (220°C) for 15–18 minutes, flipping once, until 165°F (74°C) inside."]),
        Recipe.simple(id: "quesadilla", name: "Cheesy Chicken Quesadillas", mode: .cooking, category: "Lunch", minutes: 15, emoji: "🌮",
               ingredients: ["tortillas", "chicken", "cheese", "butter"],
               steps: ["Fill a tortilla with cooked chicken and cheese, fold in half.",
                       "Cook in a buttered pan 2–3 minutes per side until golden and melted."]),
        Recipe.simple(id: "omelet", name: "Cheese Omelet", mode: .cooking, category: "Breakfast", minutes: 10, emoji: "🍳",
               ingredients: ["eggs", "cheese", "butter", "milk"],
               steps: ["Whisk eggs with a splash of milk, salt and pepper.",
                       "Melt butter in a pan over medium-low heat and pour in the eggs.",
                       "When almost set, add cheese, fold, and serve."]),
        Recipe.simple(id: "brownies", name: "Chocolate Chip Brownies", mode: .baking, category: "Dessert", minutes: 35, emoji: "🍫",
               ingredients: ["butter", "sugar", "eggs", "flour", "cocoa powder", "chocolate chips"],
               steps: ["Heat oven to 350°F (175°C) and grease an 8x8 pan.",
                       "Melt butter and mix with sugar, then beat in eggs.",
                       "Stir in flour and cocoa powder, then fold in chocolate chips.",
                       "Bake 25–30 minutes until a toothpick comes out with moist crumbs."]),
        Recipe.simple(id: "cookies", name: "Classic Chocolate Chip Cookies", mode: .baking, category: "Dessert", minutes: 25, emoji: "🍪",
               ingredients: ["butter", "sugar", "eggs", "flour", "baking soda", "chocolate chips"],
               steps: ["Heat oven to 350°F (175°C).",
                       "Cream butter and sugar, then beat in eggs.",
                       "Mix in flour and baking soda, then fold in chocolate chips.",
                       "Scoop onto a tray and bake 10–12 minutes."]),
        Recipe.simple(id: "mug-cake", name: "Vanilla Mug Cake", mode: .baking, category: "Dessert", minutes: 5, emoji: "☕️",
               ingredients: ["flour", "sugar", "milk", "butter", "baking powder"],
               steps: ["Mix flour, sugar and baking powder in a large mug.",
                       "Stir in milk and melted butter until smooth.",
                       "Microwave 70–90 seconds until set."]),
        Recipe.simple(id: "pancakes", name: "Fluffy Pancakes", mode: .baking, category: "Breakfast", minutes: 20, emoji: "🥞",
               ingredients: ["flour", "milk", "eggs", "sugar", "baking powder", "butter"],
               steps: ["Whisk flour, sugar and baking powder.",
                       "Add milk, eggs and melted butter; stir until just combined.",
                       "Cook 1/4 cup at a time on a buttered pan until bubbles form, then flip."]),
        Recipe.simple(id: "biscuits", name: "Buttermilk-Style Biscuits", mode: .baking, category: "Side", minutes: 25, emoji: "🥐",
               ingredients: ["flour", "butter", "milk", "baking powder"],
               steps: ["Heat oven to 425°F (220°C).",
                       "Cut cold butter into flour and baking powder until crumbly.",
                       "Stir in milk to make a soft dough; pat out and cut.",
                       "Bake 12–15 minutes until golden."]),
        Recipe.simple(id: "honey-garlic-bowls", name: "Honey Garlic Chicken Bowls", mode: .cooking, category: "Dinner", minutes: 30, emoji: "🍚",
               ingredients: ["chicken", "rice", "honey", "garlic", "soy sauce"],
               steps: ["Cook the rice.",
                       "Cut chicken into bites and cook in a hot pan until 165°F (74°C) inside.",
                       "Stir in garlic, honey and soy sauce; simmer 2 minutes until sticky.",
                       "Serve the chicken over rice."]),
        Recipe.simple(id: "stir-fry", name: "Chicken Stir Fry", mode: .cooking, category: "Dinner", minutes: 20, emoji: "🥢",
               ingredients: ["chicken", "broccoli", "carrots", "soy sauce", "garlic"],
               steps: ["Slice chicken thin and cook in a hot oiled pan until done; set aside.",
                       "Stir-fry broccoli and carrots 3–4 minutes.",
                       "Add garlic, soy sauce and the chicken; toss 1 minute and serve."]),
        Recipe.simple(id: "garlic-toast", name: "Cheesy Garlic Toast", mode: .cooking, category: "Snack", minutes: 10, emoji: "🍞",
               ingredients: ["bread", "butter", "garlic", "cheese"],
               steps: ["Mix soft butter with minced garlic.",
                       "Spread on bread and top with cheese.",
                       "Bake or air fry at 400°F (200°C) for 5–6 minutes until melty."])
    ]
}
