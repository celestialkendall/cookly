import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var store: AppStore
    @State private var showSignIn = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.background, Theme.card, Theme.background],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                Spacer()

                Image(systemName: "frying.pan")
                    .font(.system(size: 44))
                    .foregroundStyle(Theme.accent)
                Text("cookly")
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.accent)
                Text("what will you cook today?")
                    .foregroundStyle(.secondary)

                Spacer()

                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.15))
                        .frame(width: 220, height: 220)
                        .blur(radius: 20)
                    Text("🍓")
                        .font(.system(size: 110))
                }

                Spacer()

                Button {
                    store.finishOnboarding("get started")
                } label: {
                    PrimaryButtonLabel(title: "get started", icon: "arrow.right")
                }
                .buttonStyle(.plain)

                Button("sign in") {
                    Log.info("Sign in screen opened")
                    showSignIn = true
                }
                .foregroundStyle(.secondary)
                .padding(.vertical, 8)
            }
            .padding(24)
            .frame(maxWidth: 460)
        }
        .sheet(isPresented: $showSignIn) {
            SignInView()
        }
    }
}

/// Sign-in options from the plan. The buttons are UI only for now.
struct SignInView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var comingSoon: String? = nil

    private struct Option: Hashable {
        let title: String
        let icon: String
    }

    private let options: [Option] = [
        Option(title: "continue with apple", icon: "apple.logo"),
        Option(title: "continue with google", icon: "g.circle.fill"),
        Option(title: "continue with facebook", icon: "f.circle.fill"),
        Option(title: "continue with email", icon: "envelope.fill"),
        Option(title: "continue with phone number", icon: "phone.fill")
    ]

    var body: some View {
        VStack(spacing: 14) {
            Text("sign in")
                .font(.largeTitle.bold())
                .padding(.top, 32)
            Text("save your pantry, favorites and cookbooks across devices.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.bottom, 12)

            ForEach(options, id: \.self) { option in
                Button {
                    Log.info("Sign-in option tapped: \(option.title) (not set up yet)")
                    comingSoon = option.title
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: option.icon)
                            .frame(width: 24)
                        Text(option.title)
                        Spacer()
                    }
                    .font(.headline)
                    .padding()
                    .background(Theme.card, in: Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.08)))
                }
                .buttonStyle(.plain)
            }

            Button("continue as guest") {
                dismiss()
                store.finishOnboarding("continue as guest")
            }
            .foregroundStyle(Theme.accent)
            .padding(.top, 8)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: 460)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .alert("coming soon", isPresented: Binding(
            get: { comingSoon != nil },
            set: { if !$0 { comingSoon = nil } }
        )) {
            Button("ok", role: .cancel) {}
        } message: {
            Text("\"\(comingSoon ?? "")\" isn't set up yet. use \"continue as guest\" for now.")
        }
    }
}
