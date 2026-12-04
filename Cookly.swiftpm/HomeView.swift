import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showIdeas = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "frying.pan")
                        .font(.title)
                        .foregroundStyle(Theme.pink)
                    Text("Cookly").font(.title.bold())
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("What would you like to \(store.mode == .baking ? "bake" : "cook") today?")
                        .font(.title2.bold())
                    Text("Tell us what you have and what you like, and we'll suggest something delicious!")
                        .foregroundStyle(.secondary)
                }

                Picker("Mode", selection: $store.mode) {
                    ForEach(Mode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                if sizeClass == .regular {
                    HStack(alignment: .top, spacing: 16) { sections }
                } else {
                    VStack(spacing: 16) { sections }
                }

                Button {
                    showIdeas = true
                } label: {
                    Label("Get Ideas", systemImage: "sparkles")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.pink, in: Capsule())
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Popular \(store.mode.rawValue) Ideas")
                        .font(.title3.bold())
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Recipes.all.filter { $0.mode == store.mode }) { recipe in
                                RecipeCard(recipe: recipe)
                            }
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationDestination(isPresented: $showIdeas) { IdeasView() }
    }

    @ViewBuilder private var sections: some View {
        ChipSection(title: "Your Ingredients", placeholder: "e.g. chicken breast", items: $store.ingredients)
        ChipSection(title: "Foods You Like", placeholder: "e.g. brownies", items: $store.likes)
    }
}

struct ChipSection: View {
    let title: String
    let placeholder: String
    @Binding var items: [String]
    @State private var adding = false
    @State private var newItem = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                Button {
                    newItem = ""
                    adding = true
                } label: {
                    Label("Add", systemImage: "plus")
                        .font(.subheadline)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Theme.pink.opacity(0.25), in: Capsule())
                }
            }

            if items.isEmpty {
                Text("Nothing added yet").foregroundStyle(.secondary).font(.subheadline)
            } else {
                FlowLayout {
                    ForEach(items, id: \.self) { item in
                        HStack(spacing: 6) {
                            Text(item)
                            Button {
                                items.removeAll { $0 == item }
                            } label: {
                                Image(systemName: "xmark").font(.caption2)
                            }
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Remove \(item)")
                        }
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.chip, in: Capsule())
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
        .alert("Add to \(title)", isPresented: $adding) {
            TextField(placeholder, text: $newItem)
            Button("Add") { addItems() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Tip: separate several with commas.")
        }
    }

    private func addItems() {
        for part in newItem.split(separator: ",") {
            let item = part.trimmingCharacters(in: .whitespaces).lowercased()
            if !item.isEmpty && !items.contains(item) {
                items.append(item)
            }
        }
    }
}
