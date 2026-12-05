import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @State private var confirmLogOut = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("settings")
                    .font(.largeTitle.bold())
                    .padding(.top, 8)

                SettingsSection("appearance") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("theme")
                        HStack(spacing: 12) {
                            ForEach(Palette.presets) { palette in
                                swatch(palette)
                            }
                        }
                    }
                    .padding()
                    Divider()
                    NavigationLink {
                        ThemePickerView(currentID: store.themeID, hue: store.customHue)
                    } label: {
                        SettingsRow(title: "customize colors", chevron: true)
                    }
                    .buttonStyle(.plain)
                }

                SettingsSection("general") {
                    toggleRow("notifications", isOn: $store.notificationsOn)
                    Divider()
                    toggleRow("save search history", isOn: $store.saveSearchHistory)
                    Divider()
                    toggleRow("auto-add ingredients", isOn: $store.autoAddIngredients)
                    Divider()
                    NavigationLink {
                        FoodsYouLikeView()
                    } label: {
                        SettingsRow(title: "foods you like", detail: "\(store.likes.count)", chevron: true)
                    }
                    .buttonStyle(.plain)
                }

                SettingsSection {
                    NavigationLink {
                        AboutView()
                    } label: {
                        SettingsRow(title: "about cookly", chevron: true)
                    }
                    .buttonStyle(.plain)
                    Divider()
                    NavigationLink {
                        HelpView()
                    } label: {
                        SettingsRow(title: "help & support", chevron: true)
                    }
                    .buttonStyle(.plain)
                    Divider()
                    Button {
                        confirmLogOut = true
                    } label: {
                        SettingsRow(title: "log out", tint: Theme.accent)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog("log out of cookly?", isPresented: $confirmLogOut, titleVisibility: .visible) {
            Button("log out", role: .destructive) { store.logOut() }
            Button("cancel", role: .cancel) {}
        } message: {
            Text("your pantry and favorites stay on this device.")
        }
    }

    private func swatch(_ palette: Palette) -> some View {
        let selected = store.themeID == palette.id
        return Button {
            store.themeID = palette.id
        } label: {
            Circle()
                .fill(LinearGradient(colors: [palette.accent, palette.card],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 34, height: 34)
                .overlay(Circle().stroke(selected ? Color.white : Color.clear, lineWidth: 2).padding(-4))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(palette.name) theme")
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .tint(Theme.accent)
            .padding(.horizontal)
            .padding(.vertical, 10)
    }
}

/// A rounded card of settings rows with an optional small title above it.
struct SettingsSection<Content: View>: View {
    let title: String?
    let content: Content

    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.leading, 4)
            }
            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
        }
    }
}

struct SettingsRow: View {
    let title: String
    var detail: String? = nil
    var chevron = false
    var tint: Color = .primary

    var body: some View {
        HStack {
            Text(title).foregroundStyle(tint)
            Spacer()
            if let detail {
                Text(detail).foregroundStyle(.secondary)
            }
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

struct FoodsYouLikeView: View {
    @EnvironmentObject var store: AppStore
    @State private var adding = false
    @State private var newItem = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("add foods, desserts and pastries you love. cookly uses them to recommend recipes.")
                    .foregroundStyle(.secondary)

                if store.likes.isEmpty {
                    Text("nothing added yet")
                        .foregroundStyle(.secondary)
                } else {
                    FlowLayout {
                        ForEach(store.likes, id: \.self) { like in
                            HStack(spacing: 6) {
                                Text(like)
                                Button {
                                    store.removeLike(like)
                                } label: {
                                    Image(systemName: "xmark").font(.caption2)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(.secondary)
                                .accessibilityLabel("Remove \(like)")
                            }
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Theme.chip, in: Capsule())
                        }
                    }
                }

                Button {
                    newItem = ""
                    adding = true
                } label: {
                    CapsuleLinkLabel(title: "add food")
                }
                .buttonStyle(.plain)
            }
            .padding()
            .frame(maxWidth: 700, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationTitle("foods you like")
        .navigationBarTitleDisplayMode(.inline)
        .alert("add a food you like", isPresented: $adding) {
            TextField("e.g. brownies", text: $newItem)
                .textInputAutocapitalization(.never)
            Button("add") { store.addLike(newItem) }
            Button("cancel", role: .cancel) {}
        } message: {
            Text("tip: add several at once with commas.")
        }
    }
}

struct AboutView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "frying.pan")
                .font(.system(size: 44))
                .foregroundStyle(Theme.accent)
            Text("cookly")
                .font(.largeTitle.bold())
            Text("version 0.2 · test build")
                .foregroundStyle(.secondary)
            Text("find recipes from what you have and what you love.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .navigationTitle("about")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct HelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                helpItem("add ingredients", "go to the pantry tab and tap \"add ingredient\". add several at once with commas.")
                helpItem("find recipes", "use search, the category chips on home, or \"what can i make?\".")
                helpItem("cooking vs baking", "switch the mode on the home screen to change recommendations.")
                helpItem("timers", "steps with a wait time have a timer button on the recipe page and in cook mode.")
                helpItem("change colors", "settings → customize colors.")
            }
            .padding()
            .frame(maxWidth: 700, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationTitle("help & support")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func helpItem(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.headline)
            Text(text).foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
    }
}
