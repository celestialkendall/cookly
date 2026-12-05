import SwiftUI

/// Shows the welcome screen until the user gets started, then the main app.
struct RootView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        Group {
            if store.hasOnboarded {
                // .id makes the whole app redraw when the theme changes.
                MainTabView().id(store.themeKey)
            } else {
                WelcomeView()
            }
        }
        .tint(Theme.accent)
        .animation(.easeInOut(duration: 0.3), value: store.hasOnboarded)
    }
}

struct MainTabView: View {
    @EnvironmentObject var store: AppStore
    @State private var showAssistant = false

    var body: some View {
        ZStack {
            tab(.home) { HomeView() }
            tab(.pantry) { PantryView() }
            tab(.favorites) { FavoritesView() }
            tab(.settings) { SettingsView() }
        }
        .safeAreaInset(edge: .bottom) {
            TabBar(showAssistant: $showAssistant)
        }
        .background(Theme.background.ignoresSafeArea())
        .sheet(isPresented: $showAssistant) {
            AssistantComingSoonView()
                .presentationDetents([.medium, .large])
        }
    }

    /// Keeps every tab alive so each one remembers where you were.
    private func tab<Content: View>(_ tab: Tab, @ViewBuilder content: () -> Content) -> some View {
        let selected = store.selectedTab == tab
        return NavigationStack { content() }
            .opacity(selected ? 1 : 0)
            .allowsHitTesting(selected)
            .accessibilityHidden(!selected)
    }
}

/// Floating bottom bar with the AI button in the middle.
struct TabBar: View {
    @EnvironmentObject var store: AppStore
    @Binding var showAssistant: Bool

    var body: some View {
        HStack(spacing: 0) {
            item(.home, icon: "house", title: "home")
            item(.pantry, icon: "archivebox", title: "pantry")

            Button {
                Log.info("AI button tapped (assistant not built yet)")
                showAssistant = true
            } label: {
                Image(systemName: "sparkles")
                    .font(.title3.bold())
                    .foregroundStyle(.black)
                    .frame(width: 52, height: 52)
                    .background(Theme.accent, in: Circle())
                    .shadow(color: Theme.accent.opacity(0.5), radius: 10)
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .accessibilityLabel("AI kitchen assistant")

            item(.favorites, icon: "heart", title: "favorites")
            item(.settings, icon: "gearshape", title: "settings")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.08)))
        .frame(maxWidth: 520)
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }

    private func item(_ tab: Tab, icon: String, title: String) -> some View {
        let selected = store.selectedTab == tab
        return Button {
            if !selected { Log.info("Tab → \(title)") }
            store.selectedTab = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: selected ? icon + ".fill" : icon)
                    .font(.system(size: 19))
                Text(title).font(.caption2)
            }
            .foregroundStyle(selected ? Theme.accent : Color.secondary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Placeholder for the AI kitchen assistant (center button).
struct AssistantComingSoonView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 44))
                .foregroundStyle(Theme.accent)
            Text("kitchen assistant")
                .font(.title2.bold())
            Text("soon you'll be able to ask about recipes, ingredients, swaps and instructions here.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Pill(text: "coming soon", icon: "clock")
            Button("close") { dismiss() }
                .padding(.top)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}
