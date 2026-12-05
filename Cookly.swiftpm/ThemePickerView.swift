import SwiftUI

/// "choose a theme" screen from the mockup.
struct ThemePickerView: View {
    @EnvironmentObject var store: AppStore
    @State private var selected: String
    @State private var hue: Double

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 14)]

    init(currentID: String, hue: Double) {
        _selected = State(initialValue: currentID)
        _hue = State(initialValue: hue)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("choose a theme")
                        .font(.largeTitle.bold())
                    Text("make cookly yours!")
                        .foregroundStyle(.secondary)
                }

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(Palette.presets) { palette in
                        card(palette)
                    }
                }

                customColor

                Button {
                    Log.info("Apply theme tapped: \(selected)")
                    store.customHue = hue
                    store.themeID = selected
                } label: {
                    PrimaryButtonLabel(title: "apply theme", icon: "checkmark")
                }
                .buttonStyle(.plain)
            }
            .padding()
            .frame(maxWidth: 800)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func card(_ palette: Palette) -> some View {
        let isSelected = selected == palette.id
        return Button {
            selected = palette.id
            Log.info("Theme preview: \(palette.name)")
        } label: {
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 18)
                    .fill(LinearGradient(colors: palette.preview, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 110)
                    .overlay(Text(palette.emoji).font(.system(size: 48)))
                    .overlay(alignment: .topTrailing) {
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.white)
                                .padding(8)
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(isSelected ? Color.white : Color.clear, lineWidth: 2)
                    )
                Text(palette.name)
                    .font(.subheadline)
                    .foregroundStyle(isSelected ? Color.primary : Color.secondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(palette.name) theme")
    }

    private var customColor: some View {
        let isSelected = selected == "custom"
        let color = Color(hue: hue, saturation: 0.45, brightness: 1.0)
        let rainbow = (0...10).map { Color(hue: Double($0) / 10, saturation: 0.7, brightness: 1.0) }

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("custom color")
                Spacer()
                Circle()
                    .fill(color)
                    .frame(width: 26, height: 26)
                    .overlay(Circle().stroke(isSelected ? Color.white : Color.clear, lineWidth: 2).padding(-3))
            }
            Capsule()
                .fill(LinearGradient(colors: rainbow, startPoint: .leading, endPoint: .trailing))
                .frame(height: 10)
            Slider(value: $hue, in: 0...1, onEditingChanged: { editing in
                if editing { selected = "custom" }
            })
            .tint(color)
        }
        .padding()
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
    }
}
