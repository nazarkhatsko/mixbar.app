// Generates AppIcon.iconset (all sizes); iconutil then turns it into an .icns file.
// Usage: swift scripts/make_icon.swift <output-folder.iconset>
import AppKit

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.iconset"
try FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: r, green: g, blue: b, alpha: a)
}

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let ctx = NSGraphicsContext.current!.cgContext
    let s = CGFloat(px)

    // macOS icon grid: the body takes ~80% of the canvas.
    let inset = s * 0.098
    let body = NSRect(x: inset, y: inset + s * 0.01, width: s - inset * 2, height: s - inset * 2)
    let radius = body.width * 0.225
    let shape = NSBezierPath(roundedRect: body, xRadius: radius, yRadius: radius)

    // Drop shadow under the icon
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.012), blur: s * 0.035, color: color(0.25, 0.15, 0.45, 0.45).cgColor)
    color(0.80, 0.78, 0.95).setFill()
    shape.fill()
    ctx.restoreGState()

    // Pearl body: lilac → ice blue → pink, with a holographic sweep
    NSGradient(colors: [color(0.93, 0.90, 1.00), color(0.80, 0.90, 0.99), color(0.99, 0.84, 0.95)])!
        .draw(in: shape, angle: -60)
    ctx.saveGState()
    shape.addClip()
    let sweep = NSBezierPath(ovalIn: NSRect(x: body.minX - body.width * 0.3, y: body.minY + body.height * 0.15,
                                            width: body.width * 1.6, height: body.height * 0.5))
    NSGradient(colors: [color(0.45, 0.90, 1.00, 0), color(0.45, 0.90, 1.00, 0.35),
                        color(0.75, 0.55, 1.00, 0.35), color(1.00, 0.45, 0.85, 0)])!.draw(in: sweep, angle: 20)

    // Glossy highlight on the top half
    let gloss = NSBezierPath(roundedRect: NSRect(x: body.minX + body.width * 0.06, y: body.midY + body.height * 0.06,
                                                 width: body.width * 0.88, height: body.height * 0.40),
                             xRadius: radius * 0.8, yRadius: radius * 0.8)
    NSGradient(colors: [color(1, 1, 1, 0.75), color(1, 1, 1, 0.05)])!.draw(in: gloss, angle: -90)
    ctx.restoreGState()

    // Chrome bevel
    let bevel = NSBezierPath(roundedRect: body.insetBy(dx: s * 0.006, dy: s * 0.006), xRadius: radius, yRadius: radius)
    bevel.lineWidth = max(1, s * 0.012)
    color(1, 1, 1, 0.9).setStroke()
    bevel.stroke()
    color(0.45, 0.42, 0.65, 0.35).setStroke()
    let outer = NSBezierPath(roundedRect: body, xRadius: radius, yRadius: radius)
    outer.lineWidth = max(1, s * 0.004)
    outer.stroke()

    // Three mixer faders: grooves with glossy gel knobs (cyan, lilac, pink)
    let trackHeight = s * 0.46
    let trackWidth = s * 0.045
    let knobWidth = s * 0.15
    let knobHeight = s * 0.085
    let bottom = (s - trackHeight) / 2 - s * 0.02
    let knobs: [(CGFloat, NSColor)] = [(0.70, color(0.07, 0.74, 0.94)), (0.35, color(0.58, 0.46, 1.00)), (0.55, color(1.00, 0.33, 0.75))]
    for (index, (position, gel)) in knobs.enumerated() {
        let x = s * (0.32 + CGFloat(index) * 0.18)
        let track = NSRect(x: x - trackWidth / 2, y: bottom, width: trackWidth, height: trackHeight)
        let groove = NSBezierPath(roundedRect: track, xRadius: trackWidth / 2, yRadius: trackWidth / 2)
        color(0.30, 0.28, 0.50, 0.28).setFill()
        groove.fill()
        color(1, 1, 1, 0.8).setStroke()
        groove.lineWidth = max(0.5, s * 0.003)
        groove.stroke()

        let knobY = bottom + trackHeight * position - knobHeight / 2
        let knobRect = NSRect(x: x - knobWidth / 2, y: knobY, width: knobWidth, height: knobHeight)
        let knob = NSBezierPath(roundedRect: knobRect, xRadius: knobHeight / 2, yRadius: knobHeight / 2)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.008), blur: s * 0.025, color: gel.withAlphaComponent(0.6).cgColor)
        gel.setFill()
        knob.fill()
        ctx.restoreGState()
        NSGradient(colors: [gel.blended(withFraction: 0.35, of: .white)!, gel])!.draw(in: knob, angle: -90)
        let shine = NSBezierPath(roundedRect: NSRect(x: knobRect.minX + knobWidth * 0.15, y: knobRect.midY,
                                                     width: knobWidth * 0.7, height: knobHeight * 0.38),
                                 xRadius: knobHeight * 0.2, yRadius: knobHeight * 0.2)
        NSGradient(colors: [color(1, 1, 1, 0.9), color(1, 1, 1, 0.1)])!.draw(in: shine, angle: -90)
    }

    // Sparkle in the top-right corner
    let c = CGPoint(x: body.maxX - body.width * 0.17, y: body.maxY - body.height * 0.17)
    let r = s * 0.065, w = r * 0.22
    let star = NSBezierPath()
    star.move(to: CGPoint(x: c.x, y: c.y + r))
    star.curve(to: CGPoint(x: c.x + r, y: c.y), controlPoint1: CGPoint(x: c.x + w, y: c.y + w), controlPoint2: CGPoint(x: c.x + w, y: c.y + w))
    star.curve(to: CGPoint(x: c.x, y: c.y - r), controlPoint1: CGPoint(x: c.x + w, y: c.y - w), controlPoint2: CGPoint(x: c.x + w, y: c.y - w))
    star.curve(to: CGPoint(x: c.x - r, y: c.y), controlPoint1: CGPoint(x: c.x - w, y: c.y - w), controlPoint2: CGPoint(x: c.x - w, y: c.y - w))
    star.curve(to: CGPoint(x: c.x, y: c.y + r), controlPoint1: CGPoint(x: c.x - w, y: c.y + w), controlPoint2: CGPoint(x: c.x - w, y: c.y + w))
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: s * 0.02, color: color(1, 0.4, 0.85, 0.8).cgColor)
    NSColor.white.setFill()
    star.fill()
    ctx.restoreGState()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for base in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
        try render(base * scale).write(to: URL(fileURLWithPath: outDir).appendingPathComponent(name))
    }
}
print("✓ Icons generated in \(outDir)")
