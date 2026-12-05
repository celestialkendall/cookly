import SwiftUI

/// Full-screen, one step at a time, big text, screen stays awake.
struct CookModeView: View {
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe

    @State private var index = 0
    @State private var timer: TimerRequest? = nil
    @State private var showIngredients = false

    private struct Page {
        let section: String?
        let step: Step
    }

    private var pages: [Page] {
        recipe.stepGroups.flatMap { group in
            group.steps.map { Page(section: group.title, step: $0) }
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button("done") { dismiss() }
                    .font(.headline)
                Spacer()
                Text("step \(index + 1) of \(pages.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    showIngredients = true
                } label: {
                    Image(systemName: "list.bullet")
                        .font(.headline)
                }
                .accessibilityLabel("Ingredients")
            }

            ProgressView(value: Double(index + 1), total: Double(max(pages.count, 1)))
                .tint(Theme.accent)

            TabView(selection: $index) {
                ForEach(Array(pages.enumerated()), id: \.offset) { i, page in
                    VStack(spacing: 24) {
                        Spacer()
                        if let section = page.section {
                            Text(section.uppercased())
                                .font(.subheadline.bold())
                                .foregroundStyle(Theme.accent)
                                .multilineTextAlignment(.center)
                        }
                        Text(page.step.text)
                            .font(.system(size: 32, weight: .semibold))
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.6)
                        if let minutes = page.step.timerMinutes {
                            Button {
                                timer = TimerRequest(minutes: minutes, label: page.step.text)
                            } label: {
                                Label("Start \(minutes) min timer", systemImage: "timer")
                                    .font(.headline)
                                    .foregroundStyle(Theme.accent)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 10)
                                    .background(Theme.accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    .frame(maxWidth: 700)
                    .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            HStack(spacing: 12) {
                Button {
                    withAnimation { index -= 1 }
                } label: {
                    Label("back", systemImage: "chevron.left")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.chip, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(index == 0)
                .opacity(index == 0 ? 0.4 : 1)

                Button {
                    if index < pages.count - 1 {
                        withAnimation { index += 1 }
                    } else {
                        dismiss()
                    }
                } label: {
                    PrimaryButtonLabel(title: index < pages.count - 1 ? "next" : "finish",
                                       icon: index < pages.count - 1 ? "chevron.right" : "checkmark")
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(Theme.background)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            Log.info("Cook mode closed on step \(index + 1) of \(pages.count)")
        }
        .onChange(of: index) { Log.info("Cook mode: step \(index + 1) of \(pages.count)") }
        .sheet(item: $timer) { request in
            TimerView(request: request)
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showIngredients) {
            NavigationStack {
                List {
                    ForEach(Array(recipe.ingredientGroups.enumerated()), id: \.offset) { _, group in
                        Section(group.title ?? "Ingredients") {
                            ForEach(Array(group.items.enumerated()), id: \.offset) { _, item in
                                Text(item.amount.isEmpty ? item.name.capitalized : "\(item.amount) \(item.name)")
                            }
                        }
                    }
                }
                .navigationTitle("Ingredients")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    Button("Close") { showIngredients = false }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }
}
