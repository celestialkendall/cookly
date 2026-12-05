import SwiftUI

struct PantryView: View {
    @EnvironmentObject var store: AppStore
    @State private var editing = false
    @State private var adding = false
    @State private var newName = ""
    @State private var newAmount = ""

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(store.ingredients, id: \.self) { name in
                        tile(name)
                    }
                    addTile
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("missing something?")
                        .font(.title3.bold())
                    Text("search for recipes with what you have, or browse ideas!")
                        .foregroundStyle(.secondary)
                    NavigationLink {
                        IdeasView()
                    } label: {
                        CapsuleLinkLabel(title: "browse recipes")
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
                .padding(.top, 8)
            }
            .padding()
            .frame(maxWidth: 1000)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .toolbar(.hidden, for: .navigationBar)
        .alert("add ingredient", isPresented: $adding) {
            TextField("name, e.g. eggs", text: $newName)
                .textInputAutocapitalization(.never)
            TextField("amount (optional), e.g. 12", text: $newAmount)
            Button("add") { store.addIngredients(newName, amount: newAmount) }
            Button("cancel", role: .cancel) {}
        } message: {
            Text("tip: add several at once with commas.")
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "archivebox")
                .font(.system(size: 34))
                .foregroundStyle(Theme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("my pantry")
                    .font(.largeTitle.bold())
                Text("keep track of what you have!")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                editing.toggle()
                Log.info("Pantry edit mode: \(editing ? "on" : "off")")
            } label: {
                Text(editing ? "done" : "edit pantry")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(editing ? Theme.accent : Theme.chip, in: Capsule())
                    .foregroundStyle(editing ? Color.black : Color.primary)
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
    }

    private func tile(_ name: String) -> some View {
        VStack(spacing: 6) {
            Text(PantryEmoji.emoji(for: name))
                .font(.system(size: 38))
            Text(name)
                .font(.caption)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            if let amount = store.amounts[name], !amount.isEmpty {
                Text(amount)
                    .font(.caption2)
                    .foregroundStyle(Theme.accent)
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 104)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.06)))
        .overlay(alignment: .topTrailing) {
            if editing {
                Button {
                    withAnimation { store.removeIngredient(name) }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.white, .red)
                }
                .buttonStyle(.plain)
                .offset(x: 6, y: -6)
                .accessibilityLabel("Remove \(name)")
            }
        }
    }

    private var addTile: some View {
        Button {
            newName = ""
            newAmount = ""
            adding = true
        } label: {
            VStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.title2)
                Text("add ingredient")
                    .font(.caption)
            }
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, minHeight: 104)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                    .foregroundStyle(Color.secondary.opacity(0.5))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
