# Cookly

A cooking and baking idea app for iPhone and iPad, built with SwiftUI as a Swift Playgrounds project.

## Run it on iPad
1. In **Working Copy**, tap **Pull** to get the latest code (keep Auto-Sync off).
2. In the **Files** app, open `Working Copy` → `cookly` → `Cookly.swiftpm`. It opens in **Swift Playgrounds**.
3. Tap **Run** (▶). Open the **console** to see the 🍳 log lines.

## Screens (UI test build)
- **Welcome**: get started, sign in (Apple / Google / Facebook / email / phone buttons are UI only; "continue as guest" works)
- **Home**: greeting, search bar, category chips, "in your pantry" card, cooking/baking switch, recommended cards, "what can i make?"
- **Search**: live search by name, category or ingredient, filter chips, recent searches
- **Recipe page**: hero, time/yield, ingredient check-off with "+ more", add to meal plan, start cooking/baking,
  collapsible step-by-step with timers, notes, share
- **Cook mode**: one big step at a time, timers, screen stays awake
- **Pantry**: ingredient tiles with optional amounts, add (comma-separated), edit to remove, browse recipes
- **Favorites**
- **Settings**: theme swatches, notification/search history/auto-add toggles, foods you like, about, help, log out
- **Choose a theme**: 6 themes + custom color, apply theme
- **Center ✨ button**: AI assistant placeholder (coming later)

## Console log
Important events print to the console with a time, for example:
`🍳 [14:02:11] Pantry: added eggs (12) · now 9 items`
Launch info, tab changes, searches, favorites, meal plan, pantry edits, settings, theme changes,
recipe opens, steps, timers and cook mode are all logged.
