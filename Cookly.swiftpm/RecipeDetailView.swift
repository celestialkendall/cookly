import SwiftUI

struct RecipeDetailView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.horizontalSizeClass) private var sizeClass
    let recipe: Recipe

    @State private var checkedIngredients: Set<String> = []
    @State private var doneSteps: Set<String> = []
    @State private var showAllIngredients = false
    @State private var stepsExpanded = true
    @State private var timer: TimerRequest? = nil
    @State private var cooking = false

    /// How many ingredients show before "+ more" on phones.
    private let ingredientPreviewCount = 6

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                hero

                VStack(alignment: .leading, spacing: 20) {
                    header

                    if sizeClass == .regular {
                        HStack(alignment: .top, spacing: 16) {
                            VStack(spacing: 16) {
                                ingredientsCard
                                actionButtons
                            }
                            .frame(width: 360)
                            VStack(spacing: 16) {
                                stepsCard
                                if !recipe.notes.isEmpty { notesCard }
                            }
                        }
                    } else {
                        ingredientsCard
                        actionButtons
                        stepsCard
                        if !recipe.notes.isEmpty { notesCard }
                    }
                }
                .padding()
                .padding(.bottom, 8)
                .frame(maxWidth: 1000)
                .frame(maxWidth: .infinity)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
                Button {
                    store.toggleFavorite(recipe)
                } label: {
                    Image(systemName: store.isFavorite(recipe) ? "heart.fill" : "heart")
                }
                .accessibilityLabel("Favorite")
            }
        }
        .sheet(item: $timer) { request in
            TimerView(request: request)
                .presentationDetents([.medium])
        }
        .fullScreenCover(isPresented: $cooking) {
            CookModeView(recipe: recipe)
        }
        .onAppear {
            Log.info("Opened recipe: \(recipe.name) (\(recipe.ingredientCount) ingredients, \(recipe.stepCount) steps)")
        }
    }

    // MARK: - Sections

    private var hero: some View {
        RecipeImage(recipe: recipe, emojiSize: sizeClass == .regular ? 150 : 120)
            .frame(height: sizeClass == .regular ? 360 : 300)
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [.clear, Theme.background], startPoint: .top, endPoint: .bottom)
                    .frame(height: 90)
            }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(recipe.name.lowercased())
                .font(.title.bold())
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                Label(recipe.totalTime, systemImage: "clock")
                if let servings = recipe.servings {
                    Text("•")
                    Text("makes ~\(servings)")
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            if let summary = recipe.summary {
                Text(summary)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            FlowLayout {
                Pill(text: recipe.mode.rawValue.lowercased(), icon: recipe.mode.icon)
                Pill(text: recipe.category.lowercased())
                if let prep = recipe.prepTime {
                    Pill(text: "prep \(prep)", icon: "timer")
                }
                if let cook = recipe.cookTime {
                    Pill(text: "\(recipe.cookLabel.lowercased()) \(cook)", icon: "flame")
                }
                if let temp = recipe.temperature {
                    Pill(text: temp, icon: "thermometer.medium")
                }
            }
        }
    }

    private var ingredientsCard: some View {
        let allItems = recipe.ingredientGroups.flatMap { $0.items }
        let haveCount = allItems.filter { store.have($0.key) }.count
        let limit = (sizeClass == .regular || showAllIngredients) ? Int.max : ingredientPreviewCount
        let starts = groupStartIndexes

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("ingredients you'll need:")
                    .font(.headline)
                Spacer()
                Text("you have \(haveCount)/\(allItems.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(Array(recipe.ingredientGroups.enumerated()), id: \.offset) { g, group in
                if starts[g] < limit {
                    VStack(alignment: .leading, spacing: 10) {
                        if let title = group.title {
                            Text(title.lowercased())
                                .font(.caption.bold())
                                .foregroundStyle(Theme.accent)
                                .padding(.top, g == 0 ? 0 : 6)
                        }
                        ForEach(Array(group.items.enumerated()), id: \.offset) { i, item in
                            if starts[g] + i < limit {
                                ingredientRow(item, id: "\(g)-\(i)")
                            }
                        }
                    }
                }
            }

            if sizeClass != .regular && allItems.count > ingredientPreviewCount {
                Button {
                    withAnimation { showAllIngredients.toggle() }
                } label: {
                    Text(showAllIngredients ? "show less" : "+ \(allItems.count - ingredientPreviewCount) more")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20))
    }

    /// Index of each group's first ingredient across the whole list.
    private var groupStartIndexes: [Int] {
        var result: [Int] = []
        var running = 0
        for group in recipe.ingredientGroups {
            result.append(running)
            running += group.items.count
        }
        return result
    }

    private func ingredientRow(_ item: Ingredient, id: String) -> some View {
        let checked = checkedIngredients.contains(id)
        return Button {
            toggle(id, in: &checkedIngredients)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(checked ? Theme.accent : Color.secondary)
                Group {
                    if item.amount.isEmpty {
                        Text(item.name.lowercased())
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
                        .foregroundStyle(Theme.accent.opacity(0.8))
                        .accessibilityLabel("In your pantry")
                }
            }
            .font(.subheadline)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var actionButtons: some View {
        let planned = store.mealPlanIDs.contains(recipe.id)
        return VStack(spacing: 10) {
            Button {
                store.toggleMealPlan(recipe)
            } label: {
                HStack(spacing: 6) {
                    Text(planned ? "added to meal plan" : "add to meal plan")
                    Image(systemName: planned ? "checkmark" : "heart")
                }
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Theme.accent.opacity(planned ? 0.35 : 0.2), in: Capsule())
                .foregroundStyle(Theme.accent)
            }
            .buttonStyle(.plain)

            Button {
                Log.info("Cook mode started: \(recipe.name)")
                cooking = true
            } label: {
                PrimaryButtonLabel(title: recipe.mode == .baking ? "start baking" : "start cooking",
                                   icon: "play.fill")
            }
            .buttonStyle(.plain)
        }
    }

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button {
                withAnimation { stepsExpanded.toggle() }
            } label: {
                HStack(alignment: .firstTextBaseline) {
                    Text("step-by-step").font(.headline)
                    Spacer()
                    Text("\(doneSteps.count)/\(recipe.stepCount) done")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.down")
                        .font(.caption.bold())
                        .rotationEffect(.degrees(stepsExpanded ? 180 : 0))
                        .foregroundStyle(.secondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if stepsExpanded {
                ForEach(Array(recipe.stepGroups.enumerated()), id: \.offset) { g, group in
                    VStack(alignment: .leading, spacing: 12) {
                        if let title = group.title {
                            Text(title.lowercased())
                                .font(.subheadline.bold())
                                .foregroundStyle(Theme.accent)
                        }
                        if let intro = group.intro {
                            Text(intro)
                                .font(.subheadline.italic())
                                .foregroundStyle(.secondary)
                        }
                        ForEach(Array(group.steps.enumerated()), id: \.offset) { s, step in
                            stepRow(step, number: s + 1, id: "\(g)-\(s)")
                        }
                    }
                    if g < recipe.stepGroups.count - 1 {
                        Divider().overlay(Theme.chip)
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20))
    }

    private func stepRow(_ step: Step, number: Int, id: String) -> some View {
        let done = doneSteps.contains(id)
        return HStack(alignment: .top, spacing: 12) {
            Button {
                toggleStep(id, number: number)
            } label: {
                ZStack {
                    Circle().fill(done ? Theme.accent : Theme.chip)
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
                    .font(.subheadline)
                    .strikethrough(done)
                    .foregroundStyle(done ? Color.secondary : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .onTapGesture { toggleStep(id, number: number) }

                if let minutes = step.timerMinutes {
                    Button {
                        Log.info("Timer opened from step: \(minutes) min")
                        timer = TimerRequest(minutes: minutes, label: step.text)
                    } label: {
                        Label("\(minutes) min timer", systemImage: "timer")
                            .font(.caption.bold())
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Theme.accent.opacity(0.18), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("notes", systemImage: "lightbulb")
                .font(.headline)
                .foregroundStyle(Theme.gold)
            ForEach(recipe.notes, id: \.self) { note in
                HStack(alignment: .top, spacing: 8) {
                    Text("•").foregroundStyle(Theme.accent)
                    Text(note)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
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

    private func toggleStep(_ id: String, number: Int) {
        toggle(id, in: &doneSteps)
        Log.info("Step \(id) \(doneSteps.contains(id) ? "done" : "not done") · \(doneSteps.count)/\(recipe.stepCount)")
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
