import SwiftUI

/// "Soft / System" Design System — inspired by the Soft / System UI Component Study.
/// Warm Ivory ground (#F3F0EA), Soft Raised Cards (#F7F5F0), Cobalt Accent (#1456E8),
/// Sky (#5B9BF2), Mist (#D7DCE3), and Charcoal (#24262B) typography.
enum ZeusTheme {
    // MARK: - Soft / System Color Palette
    static let cobalt = Color(red: 0.078, green: 0.337, blue: 0.910)       // #1456E8
    static let sky = Color(red: 0.357, green: 0.608, blue: 0.949)          // #5B9BF2
    static let mist = Color(red: 0.843, green: 0.863, blue: 0.890)         // #D7DCE3
    static let ivory = Color(red: 0.953, green: 0.941, blue: 0.918)        // #F3F0EA
    static let card = Color(red: 0.969, green: 0.961, blue: 0.941)         // #F7F5F0
    static let insetField = Color(red: 0.929, green: 0.918, blue: 0.894)   // #EDEAE4
    static let charcoal = Color(red: 0.141, green: 0.149, blue: 0.169)     // #24262B
    static let muted = Color(red: 0.408, green: 0.424, blue: 0.459)        // #686C75
    static let hairline = Color(red: 0.886, green: 0.867, blue: 0.827)     // #E2DDD3
    static let warmShadow = Color(red: 0.722, green: 0.682, blue: 0.624)   // #B8AE9F
    static let success = Color(red: 0.118, green: 0.498, blue: 0.310)      // #1E7F4F
    static let warning = Color(red: 0.604, green: 0.357, blue: 0.000)      // #9A5B00

    // MARK: - Adaptive Grid Columns (iPad mini 8.3" & iPhone)
    static func gridColumns(for width: CGFloat, isCompact: Bool) -> [GridItem] {
        let count: Int
        if isCompact {
            count = width > 500 ? 3 : 2
        } else {
            // Tuned for iPad mini (portrait ~744pt -> 3-4 cols, landscape ~1133pt -> 5 cols)
            count = width >= 960 ? 5 : (width >= 680 ? 4 : 3)
        }
        return Array(repeating: GridItem(.flexible(), spacing: 16), count: count)
    }
}

// MARK: - Soft / System Neumorphic Card Modifier
struct SoftNeumorphicModifier: ViewModifier {
    var cornerRadius: CGFloat = 22
    var elevation: CGFloat = 8
    var isSelected: Bool = false
    var fill: Color = ZeusTheme.card

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(
                shape
                    .fill(isSelected ? ZeusTheme.cobalt.opacity(0.06) : fill)
                    .background(shape.fill(fill))
                    .shadow(
                        color: ZeusTheme.warmShadow.opacity(0.42),
                        radius: elevation * 1.4,
                        x: elevation * 0.45,
                        y: elevation * 0.75
                    )
                    .shadow(
                        color: Color.white.opacity(0.92),
                        radius: elevation * 1.2,
                        x: -elevation * 0.45,
                        y: -elevation * 0.45
                    )
            )
            .overlay(
                shape.strokeBorder(
                    isSelected ? ZeusTheme.cobalt : ZeusTheme.hairline.opacity(0.7),
                    lineWidth: isSelected ? 2 : 0.8
                )
            )
    }
}

extension View {
    func softCard(
        cornerRadius: CGFloat = 22,
        elevation: CGFloat = 8,
        isSelected: Bool = false,
        fill: Color = ZeusTheme.card
    ) -> some View {
        modifier(SoftNeumorphicModifier(
            cornerRadius: cornerRadius,
            elevation: elevation,
            isSelected: isSelected,
            fill: fill
        ))
    }
}

// MARK: - Section Header (Overline Style from Soft / System Study)
struct SoftSectionHeader: View {
    let title: LocalizedStringKey
    let rawForScriptCheck: String
    var trailing: String? = nil

    init(_ title: LocalizedStringKey, rawText: String = "", trailing: String? = nil) {
        self.title = title
        self.rawForScriptCheck = rawText
        self.trailing = trailing
    }

    private var usesWideTracking: Bool {
        // Hindi & Gujarati ligatures break if wide letter-spacing is applied
        rawForScriptCheck.unicodeScalars.allSatisfy { $0.value < 0x0900 }
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.caption.weight(.semibold))
                .tracking(usesWideTracking ? 2.2 : 0)
                .textCase(usesWideTracking ? .uppercase : nil)
                .foregroundStyle(ZeusTheme.muted)

            Spacer()

            if let trailing {
                Text(trailing)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(ZeusTheme.muted)
                    .monospacedDigit()
            }
        }
    }
}

// MARK: - Soft / System Pill Button Style
struct SoftPillButtonStyle: ButtonStyle {
    enum Variant {
        case primary
        case secondary
    }

    var variant: Variant = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(variant == .primary ? Color.white : ZeusTheme.charcoal)
            .padding(.horizontal, 22)
            .padding(.vertical, 13)
            .background(
                Capsule()
                    .fill(variant == .primary ? ZeusTheme.cobalt : ZeusTheme.card)
                    .shadow(
                        color: variant == .primary
                            ? ZeusTheme.cobalt.opacity(configuration.isPressed ? 0.15 : 0.32)
                            : ZeusTheme.warmShadow.opacity(configuration.isPressed ? 0.15 : 0.42),
                        radius: configuration.isPressed ? 3 : 8,
                        x: 0,
                        y: configuration.isPressed ? 2 : 5
                    )
                    .shadow(
                        color: variant == .primary ? .clear : Color.white.opacity(0.9),
                        radius: 6,
                        x: -3,
                        y: -3
                    )
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        variant == .primary ? Color.clear : ZeusTheme.hairline,
                        lineWidth: 0.8
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.85), value: configuration.isPressed)
    }
}

// MARK: - Soft / System Progress Indicator
struct SoftProgressBar: View {
    let ratio: Double
    var height: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            let clamped = min(max(ratio, 0), 1)
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(ZeusTheme.mist)
                Capsule()
                    .fill(ZeusTheme.cobalt)
                    .frame(width: max(height, geo.size.width * clamped))
            }
        }
        .frame(height: height)
    }
}

// MARK: - Soft / System Search Field
struct SoftSearchField: View {
    @Binding var text: String
    var prompt: LocalizedStringKey

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.body.weight(.medium))
                .foregroundStyle(ZeusTheme.muted)

            TextField(prompt, text: $text)
                .font(.body)
                .foregroundStyle(ZeusTheme.charcoal)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !text.isEmpty {
                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        text = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(ZeusTheme.muted)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            Capsule()
                .fill(ZeusTheme.insetField)
                .overlay(
                    Capsule()
                        .strokeBorder(ZeusTheme.hairline, lineWidth: 1)
                )
        )
    }
}

// MARK: - Soft / System Category Tabs (Underline Indicator)
struct SoftCategoryTabs: View {
    @Binding var selection: MediaCategory

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                ForEach(MediaCategory.allCases) { category in
                    let isSelected = selection == category
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            selection = category
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Text(category.localizedKey)
                                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                                .foregroundStyle(isSelected ? ZeusTheme.cobalt : ZeusTheme.muted)

                            Rectangle()
                                .fill(isSelected ? ZeusTheme.cobalt : Color.clear)
                                .frame(height: 2.5)
                                .clipShape(Capsule())
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
        }
    }
}
