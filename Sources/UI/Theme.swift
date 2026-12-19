import SwiftUI
import Core

// MARK: - Retro / Y2K design system
//
// MixBar looks like a pocket gadget from around 2000: a pearly, holographic chassis, bevelled modules,
// LCD read-outs, glossy gel buttons and an LED level meter. Two variants follow the window's color
// scheme: "Frost" (light) and "Midnight" (dark). Screens read the variant from `\.retro`; the root
// of every screen applies `.retroThemed()`.

/// The colors of one variant.
public struct RetroTheme: Sendable {
    public let isDark: Bool

    /// Text and symbols.
    public let ink: Color
    public let inkSoft: Color

    /// Chassis: the body of the window or popover.
    public let chassisTop: Color
    public let chassisBottom: Color
    /// Holographic sheen over the chassis.
    public let sheenOpacity: Double

    /// Bevelled modules on the chassis.
    public let panel: Color
    public let bevelLight: Color
    public let bevelDark: Color

    /// Grooves (slider tracks, unlit LEDs, picker wells).
    public let groove: Color

    /// LCD read-outs.
    public let lcdTop: Color
    public let lcdBottom: Color
    public let lcdInk: Color
    public let lcdGlow: Color

    /// Gel accents.
    public let cyan: Color
    public let pink: Color
    public let lilac: Color
    public let amber: Color

    /// Chrome (title, knobs, rings).
    public let chrome: [Color]

    public static let frost = RetroTheme(
        isDark: false,
        ink: Color(red: 0.13, green: 0.14, blue: 0.29),
        inkSoft: Color(red: 0.36, green: 0.38, blue: 0.55),
        chassisTop: Color(red: 0.96, green: 0.95, blue: 1.00),
        chassisBottom: Color(red: 0.84, green: 0.89, blue: 0.97),
        sheenOpacity: 0.28,
        panel: Color.white.opacity(0.55),
        bevelLight: Color.white,
        bevelDark: Color(red: 0.55, green: 0.60, blue: 0.76).opacity(0.75),
        groove: Color(red: 0.36, green: 0.40, blue: 0.60).opacity(0.16),
        lcdTop: Color(red: 0.80, green: 0.91, blue: 0.85),
        lcdBottom: Color(red: 0.69, green: 0.84, blue: 0.79),
        lcdInk: Color(red: 0.10, green: 0.25, blue: 0.24),
        lcdGlow: .clear,
        cyan: Color(red: 0.07, green: 0.74, blue: 0.94),
        pink: Color(red: 1.00, green: 0.33, blue: 0.75),
        lilac: Color(red: 0.58, green: 0.46, blue: 1.00),
        amber: Color(red: 0.96, green: 0.56, blue: 0.10),
        chrome: [Color(red: 0.43, green: 0.47, blue: 0.62), Color(red: 0.20, green: 0.22, blue: 0.38),
                 Color(red: 0.52, green: 0.56, blue: 0.72), Color(red: 0.25, green: 0.27, blue: 0.44)])

    public static let midnight = RetroTheme(
        isDark: true,
        ink: Color(red: 0.93, green: 0.92, blue: 1.00),
        inkSoft: Color(red: 0.63, green: 0.62, blue: 0.80),
        chassisTop: Color(red: 0.12, green: 0.09, blue: 0.24),
        chassisBottom: Color(red: 0.04, green: 0.04, blue: 0.11),
        sheenOpacity: 0.16,
        panel: Color.white.opacity(0.05),
        bevelLight: Color.white.opacity(0.16),
        bevelDark: Color.black.opacity(0.65),
        groove: Color.black.opacity(0.45),
        lcdTop: Color(red: 0.02, green: 0.08, blue: 0.11),
        lcdBottom: Color(red: 0.03, green: 0.13, blue: 0.16),
        lcdInk: Color(red: 0.36, green: 0.95, blue: 1.00),
        lcdGlow: Color(red: 0.36, green: 0.95, blue: 1.00).opacity(0.7),
        cyan: Color(red: 0.18, green: 0.90, blue: 1.00),
        pink: Color(red: 1.00, green: 0.31, blue: 0.85),
        lilac: Color(red: 0.62, green: 0.49, blue: 1.00),
        amber: Color(red: 1.00, green: 0.70, blue: 0.22),
        chrome: [Color.white, Color(red: 0.62, green: 0.66, blue: 0.84),
                 Color.white, Color(red: 0.70, green: 0.62, blue: 0.95)])

    /// Iridescent fill: cyan → lilac → pink.
    public var iridescent: LinearGradient {
        LinearGradient(colors: [cyan, lilac, pink], startPoint: .leading, endPoint: .trailing)
    }

    /// Chrome, for text and rings.
    public var chromeGradient: LinearGradient {
        LinearGradient(colors: chrome, startPoint: .top, endPoint: .bottom)
    }

    /// The holographic sheen laid over the chassis.
    public var sheen: AngularGradient {
        AngularGradient(colors: [cyan, lilac, pink, Color(red: 1, green: 0.9, blue: 0.5), cyan],
                        center: UnitPoint(x: 0.85, y: -0.2))
    }
}

extension EnvironmentValues {
    /// The Retro variant for the current color scheme (set by `.retroThemed()`).
    @Entry public var retro: RetroTheme = .frost
}

private struct RetroThemed: ViewModifier {
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content.environment(\.retro, scheme == .dark ? .midnight : .frost)
    }
}

extension View {
    /// Picks the Retro variant (Frost or Midnight) from the color scheme. Apply at a screen's root.
    public func retroThemed() -> some View { modifier(RetroThemed()) }

    /// Fills the background with the chassis: pearl or midnight, with a holographic sheen and a dot grid.
    public func retroChassis() -> some View { background(Chassis()) }

    /// Puts the content on a bevelled module.
    public func retroPanel(cornerRadius: CGFloat = 14, padding: CGFloat = 10) -> some View {
        modifier(Panel(cornerRadius: cornerRadius, padding: padding))
    }

    /// Small caps label in the gadget's monospaced type.
    public func retroLabel(size: CGFloat = 9) -> some View { modifier(RetroLabel(size: size)) }
}

// MARK: - Surfaces

private struct Chassis: View {
    @Environment(\.retro) private var retro

    var body: some View {
        ZStack {
            LinearGradient(colors: [retro.chassisTop, retro.chassisBottom], startPoint: .top, endPoint: .bottom)
            Rectangle().fill(retro.sheen).opacity(retro.sheenOpacity).blendMode(retro.isDark ? .screen : .softLight)
            DotGrid().fill(retro.ink.opacity(retro.isDark ? 0.07 : 0.06))
        }
        .ignoresSafeArea()
    }
}

/// A faint grid of dots, like a speaker grille.
private struct DotGrid: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let step: CGFloat = 6
        var y = step / 2
        while y < rect.height {
            var x = step / 2
            while x < rect.width {
                path.addEllipse(in: CGRect(x: x - 0.5, y: y - 0.5, width: 1, height: 1))
                x += step
            }
            y += step
        }
        return path
    }
}

private struct Panel: ViewModifier {
    var cornerRadius: CGFloat
    var padding: CGFloat
    @Environment(\.retro) private var retro

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .padding(padding)
            .background(shape.fill(retro.panel))
            .overlay(shape.strokeBorder(
                LinearGradient(colors: [retro.bevelLight, retro.bevelDark], startPoint: .top, endPoint: .bottom),
                lineWidth: 1))
            .shadow(color: retro.bevelDark.opacity(retro.isDark ? 0.6 : 0.35), radius: 3, y: 2)
    }
}

private struct RetroLabel: ViewModifier {
    var size: CGFloat
    @Environment(\.retro) private var retro

    func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: .bold, design: .monospaced))
            .textCase(.uppercase)
            .tracking(1.2)
            .foregroundStyle(retro.inkSoft)
    }
}

// MARK: - Read-outs

/// An LCD read-out: monospaced digits on a backlit screen.
public struct LCDText: View {
    var text: String
    var size: CGFloat
    var warning: Bool
    @Environment(\.retro) private var retro

    public init(_ text: String, size: CGFloat = 11, warning: Bool = false) {
        self.text = text
        self.size = size
        self.warning = warning
    }

    public var body: some View {
        let ink = warning ? retro.amber : retro.lcdInk
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        Text(text)
            .font(.system(size: size, weight: .bold, design: .monospaced))
            .textCase(.uppercase)
            .foregroundStyle(ink)
            .shadow(color: warning ? ink.opacity(retro.isDark ? 0.7 : 0) : retro.lcdGlow, radius: 3)
            .lineLimit(1)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(shape.fill(LinearGradient(colors: [retro.lcdTop, retro.lcdBottom], startPoint: .top, endPoint: .bottom)))
            .overlay(shape.strokeBorder(
                LinearGradient(colors: [retro.bevelDark, retro.bevelLight], startPoint: .top, endPoint: .bottom),
                lineWidth: 1))
    }
}

/// A segmented LED level meter, 0…1: cyan while safe, lilac when loud, pink near clipping.
public struct LEDMeter: View {
    var level: Float
    var segments: Int
    @Environment(\.retro) private var retro

    public init(level: Float, segments: Int = 20) {
        self.level = level
        self.segments = segments
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<segments, id: \.self) { index in
                let threshold = Float(index + 1) / Float(segments)
                let lit = level >= threshold - 0.5 / Float(segments)
                let color = color(at: Double(index) / Double(segments - 1))
                RoundedRectangle(cornerRadius: 1, style: .continuous)
                    .fill(lit ? color : retro.groove)
                    .shadow(color: lit && retro.isDark ? color.opacity(0.8) : .clear, radius: 2)
            }
        }
        .frame(height: 4)
        .animation(.linear(duration: 0.05), value: level)
        .accessibilityHidden(true)
    }

    private func color(at position: Double) -> Color {
        position < 0.6 ? retro.cyan : position < 0.85 ? retro.lilac : retro.pink
    }
}

/// A four-pointed sparkle ✦.
public struct Sparkle: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        let w = r * 0.22
        var path = Path()
        path.move(to: CGPoint(x: c.x, y: c.y - r))
        path.addQuadCurve(to: CGPoint(x: c.x + r, y: c.y), control: CGPoint(x: c.x + w, y: c.y - w))
        path.addQuadCurve(to: CGPoint(x: c.x, y: c.y + r), control: CGPoint(x: c.x + w, y: c.y + w))
        path.addQuadCurve(to: CGPoint(x: c.x - r, y: c.y), control: CGPoint(x: c.x - w, y: c.y + w))
        path.addQuadCurve(to: CGPoint(x: c.x, y: c.y - r), control: CGPoint(x: c.x - w, y: c.y - w))
        return path
    }
}

/// "MIXBAR" in chrome with a sparkle.
public struct ChromeWordmark: View {
    var size: CGFloat
    @Environment(\.retro) private var retro

    public init(size: CGFloat = 17) { self.size = size }

    public var body: some View {
        HStack(spacing: 5) {
            Sparkle()
                .fill(retro.iridescent)
                .frame(width: size * 0.85, height: size * 0.85)
                .shadow(color: retro.pink.opacity(retro.isDark ? 0.8 : 0.3), radius: 3)
            Text("MIXBAR")
                .font(.system(size: size, weight: .black, design: .rounded))
                .italic()
                .tracking(1.5)
                .foregroundStyle(retro.chromeGradient)
                .shadow(color: retro.isDark ? retro.cyan.opacity(0.45) : .white, radius: retro.isDark ? 4 : 0, y: retro.isDark ? 0 : 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("MixBar")
    }
}

// MARK: - Controls

/// A round, glossy gel button (mute).
public struct GelButtonStyle: ButtonStyle {
    var color: Color
    var size: CGFloat

    public init(color: Color, size: CGFloat = 30) {
        self.color = color
        self.size = size
    }

    public func makeBody(configuration: Configuration) -> some View {
        GelBubble(color: color, size: size, pressed: configuration.isPressed) { configuration.label }
    }
}

private struct GelBubble<Label: View>: View {
    var color: Color
    var size: CGFloat
    var pressed: Bool
    @ViewBuilder var label: Label
    @Environment(\.retro) private var retro

    var body: some View {
        ZStack {
            Circle().fill(LinearGradient(colors: [color.opacity(0.75), color], startPoint: .top, endPoint: .bottom))
            Circle().fill(RadialGradient(colors: [.white.opacity(0.35), .clear], center: .bottom, startRadius: 0, endRadius: size * 0.5))
            Ellipse()
                .fill(LinearGradient(colors: [.white.opacity(0.85), .white.opacity(0)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.62, height: size * 0.36)
                .offset(y: -size * 0.2)
            label
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.35), radius: 0.5, y: 0.5)
        }
        .frame(width: size, height: size)
        .overlay(Circle().strokeBorder(Color.black.opacity(retro.isDark ? 0.5 : 0.15), lineWidth: 0.5))
        .shadow(color: color.opacity(retro.isDark ? 0.7 : 0.45), radius: pressed ? 2 : 5, y: pressed ? 1 : 2)
        .scaleEffect(pressed ? 0.9 : 1)
        .brightness(pressed ? -0.08 : 0)
        .contentShape(Circle())
        .animation(.spring(duration: 0.2), value: pressed)
    }
}

/// A small chrome pill with monospaced small caps (footer buttons, Restart).
public struct PillButtonStyle: ButtonStyle {
    var prominent: Bool

    public init(prominent: Bool = false) { self.prominent = prominent }

    public func makeBody(configuration: Configuration) -> some View {
        Pill(prominent: prominent, pressed: configuration.isPressed) { configuration.label }
    }
}

private struct Pill<Label: View>: View {
    var prominent: Bool
    var pressed: Bool
    @ViewBuilder var label: Label
    @Environment(\.retro) private var retro

    var body: some View {
        let shape = Capsule()
        label
            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
            .textCase(.uppercase)
            .tracking(1)
            .foregroundStyle(prominent ? Color.white : retro.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background {
                if prominent {
                    shape.fill(retro.iridescent)
                } else {
                    shape.fill(retro.panel)
                }
            }
            .overlay(shape.fill(LinearGradient(colors: [.white.opacity(prominent ? 0.45 : 0.35), .clear],
                                               startPoint: .top, endPoint: .center)))
            .overlay(shape.strokeBorder(
                LinearGradient(colors: [retro.bevelLight, retro.bevelDark], startPoint: .top, endPoint: .bottom),
                lineWidth: 1))
            .shadow(color: prominent ? retro.pink.opacity(0.4) : retro.bevelDark.opacity(0.3), radius: pressed ? 1 : 3, y: 1)
            .scaleEffect(pressed ? 0.95 : 1)
            .contentShape(shape)
    }
}

/// A fader: an iridescent fill in a groove, a tick at 100% and a glossy chrome knob.
/// VoiceOver sees an ordinary slider.
public struct RetroSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double>
    var unity: Double
    var dimmed: Bool
    @Environment(\.retro) private var retro

    public init(value: Binding<Double>, in range: ClosedRange<Double>, unity: Double, dimmed: Bool = false) {
        _value = value
        self.range = range
        self.unity = unity
        self.dimmed = dimmed
    }

    private let knobWidth: CGFloat = 22
    private let knobHeight: CGFloat = 14

    public var body: some View {
        GeometryReader { geo in
            let usable = geo.size.width - knobWidth
            let fraction = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
            let x = usable * fraction
            let unityX = usable * (unity - range.lowerBound) / (range.upperBound - range.lowerBound) + knobWidth / 2

            ZStack(alignment: .leading) {
                // Groove
                Capsule()
                    .fill(retro.groove)
                    .overlay(Capsule().strokeBorder(
                        LinearGradient(colors: [retro.bevelDark, retro.bevelLight], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1))
                    .frame(height: 8)
                // Fill
                Capsule()
                    .fill(retro.iridescent)
                    .frame(width: x + knobWidth / 2, height: 6)
                    .padding(.leading, 1)
                    .shadow(color: retro.isDark ? retro.lilac.opacity(0.8) : .clear, radius: 3)
                    .opacity(dimmed ? 0.35 : 1)
                // 100% tick
                Rectangle()
                    .fill(retro.inkSoft.opacity(0.6))
                    .frame(width: 1, height: 14)
                    .offset(x: unityX)
                // Knob
                knob.offset(x: x)
            }
            .frame(height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                let fraction = min(max((drag.location.x - knobWidth / 2) / max(usable, 1), 0), 1)
                var newValue = range.lowerBound + fraction * (range.upperBound - range.lowerBound)
                if abs(newValue - unity) < 0.03 { newValue = unity } // snaps to 100%
                value = newValue
            })
        }
        .frame(height: 18)
        .accessibilityRepresentation {
            Slider(value: $value, in: range)
        }
    }

    private var knob: some View {
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        return shape
            .fill(LinearGradient(colors: retro.isDark
                                 ? [Color(white: 0.95), Color(white: 0.62), Color(white: 0.85)]
                                 : [.white, Color(red: 0.80, green: 0.83, blue: 0.92), .white],
                                 startPoint: .top, endPoint: .bottom))
            .overlay(Rectangle().fill(Color.black.opacity(0.25)).frame(width: 1, height: knobHeight * 0.5))
            .overlay(shape.strokeBorder(Color.black.opacity(0.25), lineWidth: 0.5))
            .frame(width: knobWidth, height: knobHeight)
            .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
    }
}

/// Segments in a groove, the chosen one lit with the iridescent gel.
public struct RetroSegmentedPicker<Value: Hashable>: View {
    @Binding var selection: Value
    var options: [(value: Value, title: String)]
    @Environment(\.retro) private var retro

    public init(selection: Binding<Value>, options: [(value: Value, title: String)]) {
        _selection = selection
        self.options = options
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.value) { option in
                let selected = option.value == selection
                Button {
                    selection = option.value
                } label: {
                    Text(option.title)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .textCase(.uppercase)
                        .tracking(0.8)
                        .foregroundStyle(selected ? Color.white : retro.inkSoft)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background {
                            if selected {
                                Capsule()
                                    .fill(retro.iridescent)
                                    .overlay(Capsule().fill(LinearGradient(colors: [.white.opacity(0.45), .clear],
                                                                           startPoint: .top, endPoint: .center)))
                                    .shadow(color: retro.pink.opacity(0.45), radius: 3, y: 1)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Capsule().fill(retro.groove))
        .overlay(Capsule().strokeBorder(
            LinearGradient(colors: [retro.bevelDark, retro.bevelLight], startPoint: .top, endPoint: .bottom),
            lineWidth: 1))
        .animation(.spring(duration: 0.25), value: selection)
    }
}

// MARK: - Model presentation

extension Appearance {
    public var title: String {
        switch self {
        case .system: L10n.Settings.appearanceSystem
        case .light: L10n.Settings.appearanceLight
        case .dark: L10n.Settings.appearanceDark
        }
    }
}
