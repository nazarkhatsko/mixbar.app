import SwiftUI
import Core

public enum Palette {
    public static let teal  = Color(red: 0.10, green: 0.68, blue: 0.78)
    public static let blue  = Color(red: 0.20, green: 0.45, blue: 0.98)
    public static let mint  = Color(red: 0.13, green: 0.77, blue: 0.55)
    public static let amber = Color(red: 0.97, green: 0.62, blue: 0.16)
    public static let red   = Color(red: 0.94, green: 0.27, blue: 0.27)

    /// The app's accent: teal → blue (matches the app icon).
    public static let accent = LinearGradient(colors: [teal, blue], startPoint: .topLeading, endPoint: .bottomTrailing)
    /// Level meters: green while safe, amber when loud, red near clipping.
    public static let meter = LinearGradient(
        stops: [.init(color: mint, location: 0), .init(color: mint, location: 0.6),
                .init(color: amber, location: 0.85), .init(color: red, location: 1)],
        startPoint: .leading, endPoint: .trailing)
}

/// A thin horizontal level meter, 0…1.
public struct LevelMeter: View {
    var level: Float

    public init(level: Float) { self.level = level }

    public var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.08))
                Rectangle()
                    .fill(Palette.meter)
                    .frame(width: geo.size.width)
                    .mask(alignment: .leading) {
                        Capsule().frame(width: geo.size.width * CGFloat(min(max(level, 0), 1)))
                    }
            }
        }
        .frame(height: 3)
        .animation(.linear(duration: 0.05), value: level)
    }
}

/// A small equalizer for the mixer header: bars that dance only while sound is actually heard.
public struct AudioBars: View {
    public enum Signal: Equatable {
        /// Nothing plays, or every measured app is quiet: the bars rest as dots.
        case silent
        /// An app has its audio stream open but isn't measured (MixBar doesn't control its sound), so
        /// whether it's really making sound is unknown: the bars stand still at half height.
        case unknown
        /// The loudest measured app, 0…1: the bars dance with it.
        case level(Float)
    }

    var signal: Signal
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ signal: Signal) {
        self.signal = signal
    }

    private var isDancing: Bool {
        if case .level = signal { return !reduceMotion }
        return false
    }

    /// How high the bars reach: 0 at rest.
    private var amplitude: Double {
        switch signal {
        case .silent: 0
        case .unknown: 0.4
        case .level(let level): 0.3 + 0.7 * Double(min(max(level, 0), 1))
        }
    }

    public var body: some View {
        TimelineView(.animation(paused: !isDancing)) { timeline in
            Bars(time: isDancing ? timeline.date.timeIntervalSinceReferenceDate : 0, amplitude: amplitude)
        }
        .frame(width: Bars.width, height: Bars.height)
        .animation(.easeOut(duration: 0.3), value: amplitude)
        .accessibilityHidden(true)
    }

    private struct Bars: View, Animatable {
        static let count = 7
        static let barWidth: CGFloat = 3
        static let spacing: CGFloat = 2
        static let height: CGFloat = 16
        static let width = CGFloat(count) * barWidth + CGFloat(count - 1) * spacing

        var time: Double
        var amplitude: Double

        var animatableData: Double {
            get { amplitude }
            set { amplitude = newValue }
        }

        var body: some View {
            Canvas { context, size in
                for index in 0..<Self.count {
                    let height = max(Self.barWidth, size.height * barHeight(index))
                    let rect = CGRect(
                        x: CGFloat(index) * (Self.barWidth + Self.spacing), y: (size.height - height) / 2,
                        width: Self.barWidth, height: height)
                    context.fill(Capsule().path(in: rect), with: .linearGradient(
                        Gradient(colors: [Palette.teal, Palette.blue]),
                        startPoint: CGPoint(x: 0, y: size.height), endPoint: CGPoint(x: size.width, y: 0)))
                }
            }
        }

        /// 0…1 of the full height. Two waves at different speeds per bar so the motion never repeats visibly;
        /// the middle bars reach higher, like a voice or a beat.
        private func barHeight(_ index: Int) -> Double {
            let i = Double(index)
            let wave = 0.5 + 0.3 * sin(time * (5.1 + i * 0.7) + i * 1.9) + 0.2 * sin(time * (8.3 - i * 0.5) + i * 0.6)
            let center = 1 - abs(i - Double(Self.count - 1) / 2) / Double(Self.count) * 0.9
            return amplitude * wave * center
        }
    }
}

/// A round icon button: mute, settings…
public struct IconButtonStyle: ButtonStyle {
    var tint: Color?

    public init(tint: Color? = nil) { self.tint = tint }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(tint ?? .secondary)
            .frame(width: 26, height: 26)
            .background(Circle().fill((tint ?? .primary).opacity(configuration.isPressed ? 0.18 : 0.08)))
            .contentShape(Circle())
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
    }
}

/// A pill button for the mixer footer: a tinted capsule that lights up under the pointer.
public struct FooterButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        FooterButton(configuration: configuration)
    }

    private struct FooterButton: View {
        let configuration: Configuration
        @State private var hovering = false

        var body: some View {
            configuration.label
                .font(.system(size: 11, weight: .medium))
                .labelStyle(.titleAndIcon)
                .foregroundStyle(hovering ? .primary : .secondary)
                .padding(.horizontal, 10)
                .frame(height: 24)
                .background(
                    Capsule().fill(.primary.opacity(configuration.isPressed ? 0.16 : hovering ? 0.11 : 0.06)))
                .overlay(Capsule().strokeBorder(.primary.opacity(0.08)))
                .contentShape(Capsule())
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .onHover { hovering = $0 }
                .animation(.easeOut(duration: 0.12), value: hovering)
        }
    }
}

/// A gradient tile with a symbol (matches the app icon).
public struct IconTile: View {
    var symbol: String
    var size: CGFloat

    public init(symbol: String, size: CGFloat = 28) {
        self.symbol = symbol
        self.size = size
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
            .fill(Palette.accent)
            .overlay(
                Image(systemName: symbol)
                    .font(.system(size: size * 0.5, weight: .semibold))
                    .foregroundStyle(.white))
            .frame(width: size, height: size)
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

/// A capsule switch with round, icon-only segments and a round thumb that slides to the selected one,
/// in the style of macOS 26's Liquid Glass. Real glass when built with the macOS 26 SDK and running there;
/// a translucent capsule otherwise.
public struct CapsulePicker<Value: Hashable>: View {
    public struct Item {
        let value: Value
        let symbol: String
        let title: String

        public init(_ value: Value, symbol: String, title: String) {
            self.value = value
            self.symbol = symbol
            self.title = title
        }
    }

    @Binding var selection: Value
    let items: [Item]

    private static var size: CGFloat { 28 }
    private static var spacing: CGFloat { 2 }
    private static var animation: Animation { .smooth(duration: 0.3) }

    public init(selection: Binding<Value>, items: [Item]) {
        _selection = selection
        self.items = items
    }

    public var body: some View {
        HStack(spacing: Self.spacing) {
            ForEach(items, id: \.value) { item in
                segment(item)
            }
        }
        // One thumb that slides under the icons, rather than one per segment appearing and vanishing.
        .background(alignment: .leading) {
            GlassThumb()
                .frame(width: Self.size, height: Self.size)
                .offset(x: CGFloat(selectedIndex) * (Self.size + Self.spacing))
                // Only the thumb animates: the selection itself changes at once, so what it switches
                // (the tab below) isn't pulled into this animation.
                .animation(Self.animation, value: selectedIndex)
        }
        .padding(3)
        .modifier(GlassCapsule())
    }

    private var selectedIndex: Int {
        items.firstIndex { $0.value == selection } ?? 0
    }

    private func segment(_ item: Item) -> some View {
        let selected = item.value == selection
        return Button {
            guard !selected else { return }
            selection = item.value
        } label: {
            Image(systemName: item.symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(selected ? AnyShapeStyle(Palette.blue) : AnyShapeStyle(.secondary))
                .frame(width: Self.size, height: Self.size)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(item.title)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// The track: Liquid Glass on macOS 26, a thin translucent capsule before.
private struct GlassCapsule: ViewModifier {
    func body(content: Content) -> some View {
        #if compiler(>=6.2) // Xcode 26: the macOS 26 SDK has glassEffect
        if #available(macOS 26, *) {
            content.glassEffect(.regular, in: .capsule)
        } else {
            fallback(content)
        }
        #else
        fallback(content)
        #endif
    }

    private func fallback(_ content: Content) -> some View {
        content
            .background(Capsule().fill(.ultraThinMaterial))
            .overlay(Capsule().strokeBorder(Color.primary.opacity(0.1)))
    }
}

/// The round highlight under the selected segment.
private struct GlassThumb: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        #if compiler(>=6.2)
        if #available(macOS 26, *) {
            Circle()
                .fill(Palette.blue.opacity(scheme == .dark ? 0.22 : 0.12))
                .glassEffect(.regular.interactive(), in: .circle)
        } else {
            fallback
        }
        #else
        fallback
        #endif
    }

    private var fallback: some View {
        Circle()
            .fill(scheme == .dark ? Color.white.opacity(0.16) : Color.white)
            .shadow(color: .black.opacity(scheme == .dark ? 0.3 : 0.12), radius: 3, y: 1)
    }
}
