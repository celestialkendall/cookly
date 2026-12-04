import SwiftUI

struct RecipeDetailView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.horizontalSizeClass) private var sizeClass
    let recipe: Recipe

    @State private var checkedIngredients: Set<String> = []
    @State private var doneSteps: Set<String> = []
    @State private var timer: TimerRequest? = nil
    @State private var cooking = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero
                header
                stats

                if sizeClass == .regular {
                    HStack(alignment: .top, spacing: 16) {
                        ingredientsCard.frame(width: 360)
                        stepsCard
                    }
                } else {
                    ingredientsCard
                    stepsCard
                }

                if !recipe.notes.isEmpty { notesCard }

                Button {
                    cooking = true
                } label: {
                    PrimaryButtonLabel(title: recipe.mode == .baking ? "Start Baking" : "Start Cooking",
                                       icon: "play.fill")
                }
                .buttonStyle(.plain)
            }
            .padding()
            .frame(maxWidth: 1000)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(item: $timer) { request in
            TimerView(request: request)
                .presentationDetents([.medium])
        }
        .fullScreenCover(isPresented: $cooking) {
            CookModeView(recipe: recipe)
        }
    }

    // MARK: - Sections

    private var hero: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 24)
                .fill(Theme.gradient(for: recipe))
                .frame(height: sizeClass == .regular ? 280 : 220)
                .overlay(
                    Text(recipe.emoji)
                        .font(.system(size: sizeClass == .regular ? 130 : 100))
                        .shadow(color: .black.opacity(0.3), radius: 12, y: 6)
                )
            HeartButton(recipe: recipe, size: 22)
                .padding(14)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Pill(text: recipe.mode.rawValue, icon: recipe.mode.icon)
                Pill(text: recipe.category)
            }
            Text(recipe.name)
                .font(.largeTitle.bold())
                .fixedSize(horizontal: false, vertical: true)
            if let summary = recipe.summary {
                Text(summary)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var stats: some View {
        var items: [Stat] = []
        if let prep = recipe.prepTime { items.append(Stat(icon: "timer", label: "Prep", value: prep)) }
        if let cook = recipe.cookTime { items.append(Stat(icon: "flame", label: recipe.cookLabel, value: cook)) }
        items.append(Stat(icon: "clock", label: "Total", value: recipe.totalTime))
        if let temp = recipe.temperature { items.append(Stat(icon: "thermometer.medium", label: "Oven", value: temp)) }
        if let servings = recipe.servings { items.append(Stat(icon: "fork.knife", label: "Makes", value: servings)) }

        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
            ForEach(items) { item in
                VStack(spacing: 6) {
                    Image(systemName: item.icon)
                        .font(.title3)
                        .foregroundStyle(Theme.pink)
                    Text(item.value)
                        .font(.subheadline.bold())
                        .multilineTextAlignment(.center)
                    Text(item.label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 90)
                .padding(.vertical, 6)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
            }
        }
    }

    private var ingredientsCard: some View {
        let haveCount = recipe.ingredientGroups
            .flatMap { $0.items }
            .filter { store.have($0.key) }
            .count

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Ingredients").font(.title3.bold())
                Spacer()
                Text("You have \(haveCount)/\(recipe.ingredientCount)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(Array(recipe.ingredientGroups.enumerated()), id: \.offset) { g, group in
                VStack(alignment: .leading, spacing: 10) {
                    if let title = group.title {
                        Text(title.uppercased())
                            .font(.caption.bold())
                            .foregroundStyle(Theme.pink)
                            .padding(.top, g == 0 ? 0 : 6)
                    }
                    ForEach(Array(group.items.enumerated()), id: \.offset) { i, item in
                        ingredientRow(item, id: "\(g)-\(i)")
                    }
                }
            }

            Text("Tap an ingredient to check it off.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20))
    }

    private func ingredientRow(_ item: Ingredient, id: String) -> some View {
        let checked = checkedIngredients.contains(id)
        return Button {
            toggle(id, in: &checkedIngredients)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(checked ? Theme.pink : Color.secondary)
                Group {
                    if item.amount.isEmpty {
                        Text(item.name.capitalized)
                    } else {
                        Text(item.amount).bold() + Text(" " + item.name)
                    }
                }
                .strikethrough(checked)
                .foregroundStyle(checked ? Color.secondary : Color.primary)
                .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 4)

                if item.optional {
                    Text("optional")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                if store.have(item.key) {
                    Image(systemName: "basket.fill")
                        .font(.caption)
                        .foregroundStyle(Theme.pink.opacity(0.8))
                        .accessibilityLabel("In your ingredients")
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("Instructions").font(.title3.bold())
                Spacer()
                Text("\(doneSteps.count)/\(recipe.stepCount) done")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(Array(recipe.stepGroups.enumerated()), id: \.offset) { g, group in
                VStack(alignment: .leading, spacing: 12) {
                    if let title = group.title {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(Theme.pink)
                    }
                    if let intro = group.intro {
                        Text(intro)
                            .font(.subheadline.italic())
                            .foregroundStyle(.secondary)
                    }
                    ForEach(Array(group.steps.enumerated()), id: \.offset) { s, step in
                        stepRow(step, number: s + 1, id: "\(g)-\(s)", section: group.title)
                    }
                }
                if g < recipe.stepGroups.count - 1 {
                    Divider().overlay(Theme.chip)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20))
    }

    private func stepRow(_ step: Step, number: Int, id: String, section: String?) -> some View {
        let done = doneSteps.contains(id)
        return HStack(alignment: .top, spacing: 12) {
            Button {
                toggle(id, in: &doneSteps)
            } label: {
                ZStack {
                    Circle().fill(done ? Theme.pink : Theme.chip)
                    if done {
                        Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.black)
                    } else {
                        Text("\(number)").font(.caption.bold())
                    }
                }
                .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(done ? "Step \(number), done" : "Mark step \(number) done")

            VStack(alignment: .leading, spacing: 8) {
                Text(step.text)
                    .strikethrough(done)
                    .foregroundStyle(done ? Color.secondary : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .onTapGesture { toggle(id, in: &doneSteps) }

                if let minutes = step.timerMinutes {
                    Button {
                        timer = TimerRequest(minutes: minutes, label: step.text)
                    } label: {
                        Label("\(minutes) min timer", systemImage: "timer")
                            .font(.caption.bold())
                            .foregroundStyle(Theme.pink)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Theme.pink.opacity(0.18), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Notes", systemImage: "lightbulb")
                .font(.title3.bold())
                .foregroundStyle(Theme.gold)
            ForEach(recipe.notes, id: \.self) { note in
                HStack(alignment: .top, spacing: 8) {
                    Text("•").foregroundStyle(Theme.pink)
                    Text(note).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Helpers

    private func toggle(_ id: String, in set: inout Set<String>) {
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
    }

    /// Preset share message plus the full recipe as text.
    private var shareText: String {
        var lines = ["Here's this recipe I made! \(recipe.emoji)", "", recipe.name]
        var facts: [String] = []
        if let prep = recipe.prepTime { facts.append("Prep \(prep)") }
        if let cook = recipe.cookTime { facts.append("\(recipe.cookLabel) \(cook)") }
        if let temp = recipe.temperature { facts.append(temp) }
        if let servings = recipe.servings { facts.append("Makes \(servings)") }
        if !facts.isEmpty { lines.append(facts.joined(separator: " · ")) }

        lines.append("")
        lines.append("INGREDIENTS")
        for group in recipe.ingredientGroups {
            if let title = group.title { lines.append(title + ":") }
            for item in group.items {
                let text = item.amount.isEmpty ? item.name : "\(item.amount) \(item.name)"
                lines.append("• " + text + (item.optional ? " (optional)" : ""))
            }
        }

        lines.append("")
        lines.append("INSTRUCTIONS")
        for group in recipe.stepGroups {
            if let title = group.title { lines.append(title) }
            for (i, step) in group.steps.enumerated() {
                lines.append("\(i + 1). \(step.text)")
            }
        }

        lines.append("")
        lines.append("Shared from Cookly")
        return lines.joined(separator: "\n")
    }
}

private struct Stat: Identifiable {
    let icon: String
    let label: String
    let value: String
    var id: String { label }
}
