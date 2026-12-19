import SwiftUI
import Core

// MARK: - Synthwave design system
//
// MixBar looks like a neon sign over a retro-future sunset: a striped sun, a perspective grid,
// glowing tube outlines, sunset gradients and scanlines. Two variants follow the window's color
// scheme: "Sunset" (light) and "Night Drive" (dark). Screens read the variant from `\.neon`;
// the root of every screen applies `.neonThemed()`.

/// The colors of one variant.
public struct NeonTheme: Sendable {
    public let isDark: Bool

    /// Text and symbols.
    public let ink: Color
    public let inkSoft: Color

    /// The sky, top to bottom.
    public let sky: [Color]
    /// Grid lines on the floor.
    public let grid: Color
    /// How strongly the sun shows.
    public let sunOpacity: Double
    /// Scanline strength.
    public let scanlines: Double

    /// Glass panels the controls sit on.
    public let panel: Color
    /// Tracks, unlit segments, wells.
    public let well: Color

    /// Neon read-outs: always a dark tube with a glowing ink, in both variants.
    public let readout: Color
    public let readoutInk: Color

    /// Neon tubes.
    public let pink: Color
    public let cyan: Color
    public let purple: Color
    public let orange: Color
    public let yellow: Color

    /// How far the glow reaches (0 = none).
    public let glow: Double

    public static let sunset = NeonTheme(
        isDark: false,
        ink: Color(red: 0.17, green: 0.05, blue: 0.29),
        inkSoft: Color(red: 0.45, green: 0.32, blue: 0.60),
        sky: [Color(red: 1.00, green: 0.95, blue: 0.90), Color(red: 1.00, green: 0.84, blue: 0.91),
              Color(red: 0.91, green: 0.84, blue: 1.00)],
        grid: Color(red: 0.62, green: 0.20, blue: 0.75).opacity(0.35),
        sunOpacity: 0.55,
        scanlines: 0.025,
        panel: Color.white.opacity(0.62),
        well: Color(red: 0.36, green: 0.16, blue: 0.52).opacity(0.13),
        readout: Color(red: 0.17, green: 0.06, blue: 0.33),
        readoutInk: Color(red: 0.36, green: 0.96, blue: 1.00),
        pink: Color(red: 0.90, green: 0.08, blue: 0.50),
        cyan: Color(red: 0.00, green: 0.62, blue: 0.75),
        purple: Color(red: 0.55, green: 0.18, blue: 0.90),
        orange: Color(red: 0.96, green: 0.42, blue: 0.00),
        yellow: Color(red: 0.98, green: 0.72, blue: 0.05),
        glow: 0.45)

    public static let nightDrive = NeonTheme(
        isDark: true,
        ink: Color(red: 0.96, green: 0.91, blue: 1.00),
        inkSoft: Color(red: 0.72, green: 0.61, blue: 0.85),
        sky: [Color(red: 0.05, green: 0.01, blue: 0.13), Color(red: 0.15, green: 0.08, blue: 0.28),
              Color(red: 0.23, green: 0.06, blue: 0.31)],
        grid: Color(red: 1.00, green: 0.18, blue: 0.59).opacity(0.45),
        sunOpacity: 0.32,
        scanlines: 0.06,
        panel: Color(red: 0.10, green: 0.04, blue: 0.18).opacity(0.72),
        well: Color.black.opacity(0.45),
        readout: Color(red: 0.03, green: 0.01, blue: 0.08),
        readoutInk: Color(red: 0.00, green: 0.94, blue: 1.00),
        pink: Color(red: 1.00, green: 0.18, blue: 0.59),
        cyan: Color(red: 0.00, green: 0.94, blue: 1.00),
        purple: Color(red: 0.69, green: 0.15, blue: 1.00),
        orange: Color(red: 1.00, green: 0.54, blue: 0.00),
        yellow: Color(red: 1.00, green: 0.83, blue: 0.10),
        glow: 1)

    /// Sunset: yellow → orange → pink → purple.
    public var sunsetGradient: LinearGradient {
        LinearGradient(colors: [yellow, orange, pink, purple], startPoint: .leading, endPoint: .trailing)
    }

    /// The same sunset, top to bottom (the sun, the wordmark).
    public var sunsetVertical: LinearGradient {
        LinearGradient(colors: [yellow, orange, pink], startPoint: .top, endPoint: .bottom)
    }

    /// A tube outline: pink → purple → cyan.
    public var tube: LinearGradient {
        LinearGradient(colors: [pink, purple, cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

extension EnvironmentValues {
    /// The Synthwave variant for the current color scheme (set by `.neonThemed()`).
    @Entry public var neon: NeonTheme = .sunset
}

private struct NeonThemed: ViewModifier {
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content.environment(\.neon, scheme == .dark ? .nightDrive : .sunset)
    }
}

extension View {
    /// Picks the Synthwave variant (Sunset or Night Drive) from the color scheme. Apply at a screen's root.
    public func neonThemed() -> some View { modifier(NeonThemed()) }

    /// Fills the background with the scene: sky, striped sun, perspective grid and scanlines.
    public func neonBackground() -> some View { background(Scene()) }

    /// Puts the content on a glass panel with a glowing tube outline.
    public func neonPanel(cornerRadius: CGFloat = 12, padding: CGFloat = 10, lit: Bool = true) -> some View {
        modifier(Panel(cornerRadius: cornerRadius, padding: padding, lit: lit))
    }

    /// Small caps in the monospaced type.
    public func neonLabel(size: CGFloat = 9) -> some View { modifier(NeonLabel(size: size)) }

    /// A soft neon glow in the given color (stronger in the dark variant).
    public func neonGlow(_ color: Color, radius: CGFloat = 4) -> some View { modifier(Glow(color: color, radius: radius)) }
}

private struct Glow: ViewModifier {
    var color: Color
    var radius: CGFloat
    @Environment(\.neon) private var neon

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.9 * neon.glow), radius: radius * 0.5)
            .shadow(color: color.opacity(0.6 * neon.glow), radius: radius * 1.5)
    }
}

// MARK: - Scene

private struct Scene: View {
    @Environment(\.neon) private var neon

    var body: some View {
        GeometryReader { geo in
            let horizon = geo.size.height - min(70, geo.size.height * 0.28)
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: neon.sky, startPoint: .top, endPoint: .bottom)

                // Striped sun sitting on the horizon, top right.
                StripedSun()
                    .fill(neon.sunsetVertical)
                    .frame(width: 150, height: 150)
                    .position(x: geo.size.width - 70, y: 44)
                    .opacity(neon.sunOpacity)
                    .blur(radius: 0.3)
                    .neonGlow(neon.pink, radius: 12)

                // Horizon line and perspective grid on the floor.
                Rectangle()
                    .fill(neon.pink.opacity(neon.isDark ? 0.8 : 0.5))
                    .frame(height: 1)
                    .offset(y: horizon)
                    .neonGlow(neon.pink, radius: 4)
                PerspectiveGrid()
                    .stroke(neon.grid, lineWidth: 1)
                    .frame(height: geo.size.height - horizon)
                    .offset(y: horizon)
                    .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                        .frame(height: geo.size.height - horizon)
                        .offset(y: horizon))

                Scanlines().fill(Color.black.opacity(neon.scanlines))
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// The classic sunset sun: a disc with horizontal gaps that widen toward the bottom.
private struct StripedSun: Shape {
    func path(in rect: CGRect) -> Path {
        var sun = Path(ellipseIn: rect)
        var cuts = Path()
        var y = rect.midY
        var gap: CGFloat = 1.5
        while y < rect.maxY {
            cuts.addRect(CGRect(x: rect.minX, y: y, width: rect.width, height: gap))
            y += gap + 7
            gap += 1.6
        }
        sun = sun.subtracting(cuts)
        return sun
    }
}

/// Lines running to a vanishing point, crossed by lines that get closer toward the horizon.
private struct PerspectiveGrid: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let vanishing = CGPoint(x: rect.midX, y: rect.minY - rect.height * 1.6)
        let count = 18
        for i in 0...count {
            let x = rect.minX - rect.width * 0.6 + rect.width * 2.2 * CGFloat(i) / CGFloat(count)
            let bottom = CGPoint(x: x, y: rect.maxY)
            let t = (rect.minY - bottom.y) / (vanishing.y - bottom.y)
            path.move(to: bottom)
            path.addLine(to: CGPoint(x: bottom.x + (vanishing.x - bottom.x) * t, y: rect.minY))
        }
        var y = rect.maxY
        var step = rect.height * 0.3
        while y > rect.minY && step > 1.5 { // the gaps shrink toward the horizon and never reach it
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
            y -= step
            step *= 0.62
        }
        return path
    }
}

private struct Scanlines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        var y: CGFloat = 0
        while y < rect.height {
            path.addRect(CGRect(x: 0, y: y, width: rect.width, height: 1))
            y += 3
        }
        return path
    }
}

private struct Panel: ViewModifier {
    var cornerRadius: CGFloat
    var padding: CGFloat
    var lit: Bool
    @Environment(\.neon) private var neon

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .padding(padding)
            .background(shape.fill(neon.panel))
            .background(shape.fill(.ultraThinMaterial).opacity(neon.isDark ? 0.3 : 0.6))
            .overlay(shape.strokeBorder(neon.tube, lineWidth: lit ? 1.2 : 0.8).opacity(lit ? 1 : 0.45))
            .shadow(color: neon.pink.opacity((lit ? 0.45 : 0.15) * neon.glow), radius: 6)
            .shadow(color: neon.purple.opacity(neon.isDark ? 0 : 0.12), radius: 6, y: 3)
    }
}

private struct NeonLabel: ViewModifier {
    var size: CGFloat
    @Environment(\.neon) private var neon

    func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: .heavy, design: .monospaced))
            .textCase(.uppercase)
            .tracking(1.5)
            .foregroundStyle(neon.inkSoft)
    }
}

// MARK: - Read-outs

/// A neon read-out: glowing monospaced text in a dark tube, the same in both variants.
public struct NeonReadout: View {
    var text: String
    var size: CGFloat
    var warning: Bool
    @Environment(\.neon) private var neon

    public init(_ text: String, size: CGFloat = 11, warning: Bool = false) {
        self.text = text
        self.size = size
        self.warning = warning
    }

    public var body: some View {
        let ink = warning ? neon.yellow : neon.readoutInk
        let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)
        Text(text)
            .font(.system(size: size, weight: .bold, design: .monospaced))
            .textCase(.uppercase)
            .foregroundStyle(ink)
            .shadow(color: ink.opacity(0.9), radius: 1.5)
            .shadow(color: ink.opacity(0.6), radius: 5)
            .lineLimit(1)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(shape.fill(neon.readout))
            .overlay(shape.strokeBorder(ink.opacity(0.35), lineWidth: 1))
    }
}

/// A level meter of thin neon bars, 0…1: cyan while safe, pink when loud, orange near clipping.
public struct NeonMeter: View {
    var level: Float
    var segments: Int
    @Environment(\.neon) private var neon

    public init(level: Float, segments: Int = 28) {
        self.level = level
        self.segments = segments
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<segments, id: \.self) { index in
                let threshold = Float(index + 1) / Float(segments)
                let lit = level >= threshold - 0.5 / Float(segments)
                let color = color(at: Double(index) / Double(segments - 1))
                Capsule()
                    .fill(lit ? color : neon.well)
                    .shadow(color: lit ? color.opacity(0.8 * neon.glow) : .clear, radius: 2)
            }
        }
        .frame(height: 3)
        .animation(.linear(duration: 0.05), value: level)
        .accessibilityHidden(true)
    }

    private func color(at position: Double) -> Color {
        position < 0.6 ? neon.cyan : position < 0.85 ? neon.pink : neon.orange
    }
}

/// "MIXBAR" in chrome-sunset italics over a neon underline.
public struct NeonWordmark: View {
    var size: CGFloat
    @Environment(\.neon) private var neon

    public init(size: CGFloat = 18) { self.size = size }

    public var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("MIXBAR")
                .font(.system(size: size, weight: .black, design: .default))
                .italic()
                .tracking(2)
                .foregroundStyle(neon.sunsetVertical)
                .shadow(color: neon.purple.opacity(0.8), radius: 0, x: 1.5, y: 1.5)
                .neonGlow(neon.pink, radius: 5)
            Capsule()
                .fill(neon.cyan)
                .frame(width: size * 4.4, height: 1.5)
                .neonGlow(neon.cyan, radius: 3)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("MixBar")
    }
}

// MARK: - Controls

/// A round neon-ring button (mute).
public struct NeonRingButtonStyle: ButtonStyle {
    var color: Color
    var size: CGFloat

    public init(color: Color, size: CGFloat = 30) {
        self.color = color
        self.size = size
    }

    public func makeBody(configuration: Configuration) -> some View {
        Ring(color: color, size: size, pressed: configuration.isPressed) { configuration.label }
    }
}

private struct Ring<Label: View>: View {
    var color: Color
    var size: CGFloat
    var pressed: Bool
    @ViewBuilder var label: Label
    @Environment(\.neon) private var neon

    var body: some View {
        ZStack {
            Circle().fill(pressed ? color.opacity(0.3) : neon.readout.opacity(neon.isDark ? 0.6 : 0.85))
            Circle().strokeBorder(color, lineWidth: 1.5)
            label
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundStyle(color)
                .shadow(color: color, radius: 2)
        }
        .frame(width: size, height: size)
        .neonGlow(color, radius: pressed ? 7 : 4)
        .scaleEffect(pressed ? 0.92 : 1)
        .contentShape(Circle())
        .animation(.spring(duration: 0.2), value: pressed)
    }
}

/// A capsule outlined in neon, with monospaced small caps (footer buttons, Restart).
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
    @Environment(\.neon) private var neon
    @State private var hovering = false

    var body: some View {
        let shape = Capsule()
        let color = prominent ? neon.pink : neon.cyan
        let lit = prominent || hovering || pressed
        label
            .font(.system(size: 9.5, weight: .heavy, design: .monospaced))
            .textCase(.uppercase)
            .tracking(1.2)
            .foregroundStyle(prominent ? Color.white : lit ? color : neon.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background {
                if prominent {
                    shape.fill(neon.sunsetGradient)
                } else {
                    shape.fill(neon.panel)
                }
            }
            .overlay(shape.strokeBorder(color.opacity(lit ? 1 : 0.55), lineWidth: 1))
            .neonGlow(color, radius: lit ? 4 : 0)
            .scaleEffect(pressed ? 0.95 : 1)
            .contentShape(shape)
            .onHover { hovering = $0 }
            .animation(.easeOut(duration: 0.15), value: hovering)
    }
}

/// A fader: a sunset beam in a dark track, a tick at 100% and a glowing knob.
/// VoiceOver sees an ordinary slider.
public struct NeonSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double>
    var unity: Double
    var dimmed: Bool
    @Environment(\.neon) private var neon

    public init(value: Binding<Double>, in range: ClosedRange<Double>, unity: Double, dimmed: Bool = false) {
        _value = value
        self.range = range
        self.unity = unity
        self.dimmed = dimmed
    }

    private let knob: CGFloat = 14

    public var body: some View {
        GeometryReader { geo in
            let usable = geo.size.width - knob
            let span = range.upperBound - range.lowerBound
            let x = usable * (value - range.lowerBound) / span
            let unityX = usable * (unity - range.lowerBound) / span + knob / 2

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(neon.well)
                    .overlay(Capsule().strokeBorder(neon.purple.opacity(0.35), lineWidth: 0.5))
                    .frame(height: 6)
                Capsule()
                    .fill(neon.sunsetGradient)
                    .frame(width: x + knob / 2, height: 3)
                    .padding(.leading, 1.5)
                    .neonGlow(neon.pink, radius: 3)
                    .opacity(dimmed ? 0.3 : 1)
                Rectangle()
                    .fill(neon.inkSoft.opacity(0.7))
                    .frame(width: 1, height: 12)
                    .offset(x: unityX)
                Circle()
                    .fill(Color.white)
                    .overlay(Circle().strokeBorder(neon.cyan, lineWidth: 2.5))
                    .frame(width: knob, height: knob)
                    .neonGlow(neon.cyan, radius: 4)
                    .offset(x: x)
            }
            .frame(height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                let fraction = min(max((drag.location.x - knob / 2) / max(usable, 1), 0), 1)
                var newValue = range.lowerBound + fraction * span
                if abs(newValue - unity) < 0.03 { newValue = unity } // snaps to 100%
                value = newValue
            })
        }
        .frame(height: 18)
        .accessibilityRepresentation {
            Slider(value: $value, in: range)
        }
    }
}

/// Segments in a dark tube; the chosen one lights up in the sunset gradient.
public struct NeonSegmentedPicker<Value: Hashable>: View {
    @Binding var selection: Value
    var options: [(value: Value, title: String)]
    @Environment(\.neon) private var neon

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
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .textCase(.uppercase)
                        .tracking(0.8)
                        .foregroundStyle(selected ? Color.white : neon.inkSoft)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background {
                            if selected {
                                Capsule().fill(neon.sunsetGradient).neonGlow(neon.pink, radius: 4)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Capsule().fill(neon.well))
        .overlay(Capsule().strokeBorder(neon.purple.opacity(0.5), lineWidth: 1))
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
