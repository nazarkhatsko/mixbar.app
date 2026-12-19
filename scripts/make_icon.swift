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
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.012), blur: s * 0.035, color: color(0.02, 0.15, 0.3, 0.45).cgColor)
    color(0.10, 0.60, 0.80).setFill()
    shape.fill()
    ctx.restoreGState()

    // Main gradient: teal → blue (top-left to bottom-right)
    let gradient = NSGradient(colors: [color(0.12, 0.76, 0.82), color(0.14, 0.58, 0.92), color(0.22, 0.42, 0.98)])!
    gradient.draw(in: shape, angle: -45)

    // Glossy highlight at the top
    ctx.saveGState()
    shape.addClip()
    let gloss = NSBezierPath(ovalIn: NSRect(x: body.minX - body.width * 0.25, y: body.midY,
                                            width: body.width * 1.5, height: body.height * 0.95))
    NSGradient(colors: [color(1, 1, 1, 0.22), color(1, 1, 1, 0)])!.draw(in: gloss, angle: -90)
    ctx.restoreGState()

    // Thin light border
    color(1, 1, 1, 0.28).setStroke()
    let border = NSBezierPath(roundedRect: body.insetBy(dx: s * 0.003, dy: s * 0.003), xRadius: radius, yRadius: radius)
    border.lineWidth = max(1, s * 0.006)
    border.stroke()

    // Three mixer faders: white tracks with knobs at different heights.
    let trackHeight = s * 0.46
    let trackWidth = s * 0.035
    let knobWidth = s * 0.13
    let knobHeight = s * 0.075
    let bottom = (s - trackHeight) / 2
    let knobPositions: [CGFloat] = [0.70, 0.35, 0.55]
    for (index, position) in knobPositions.enumerated() {
        let x = s * (0.32 + CGFloat(index) * 0.18)
        let track = NSRect(x: x - trackWidth / 2, y: bottom, width: trackWidth, height: trackHeight)
        color(1, 1, 1, 0.45).setFill()
        NSBezierPath(roundedRect: track, xRadius: trackWidth / 2, yRadius: trackWidth / 2).fill()

        let knobY = bottom + trackHeight * position - knobHeight / 2
        let knob = NSRect(x: x - knobWidth / 2, y: knobY, width: knobWidth, height: knobHeight)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.008), blur: s * 0.02, color: color(0.02, 0.1, 0.35, 0.4).cgColor)
        NSColor.white.setFill()
        NSBezierPath(roundedRect: knob, xRadius: knobHeight * 0.3, yRadius: knobHeight * 0.3).fill()
        ctx.restoreGState()
    }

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
