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
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.012), blur: s * 0.035, color: color(0.15, 0.0, 0.3, 0.5).cgColor)
    color(0.10, 0.03, 0.22).setFill()
    shape.fill()
    ctx.restoreGState()

    ctx.saveGState()
    shape.addClip()

    // Night sky: deep indigo → purple → magenta haze at the horizon
    NSGradient(colors: [color(0.05, 0.01, 0.13), color(0.17, 0.06, 0.32), color(0.42, 0.08, 0.40)])!.draw(in: shape, angle: -90)

    // Striped sun on the horizon
    let horizon = body.minY + body.height * 0.36
    let sunRadius = body.width * 0.30
    let sunRect = NSRect(x: body.midX - sunRadius, y: horizon - sunRadius * 0.15, width: sunRadius * 2, height: sunRadius * 2)
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: s * 0.06, color: color(1, 0.2, 0.6, 0.9).cgColor)
    let sun = NSBezierPath(ovalIn: sunRect)
    color(1, 0.4, 0.5).setFill()
    sun.fill()
    ctx.restoreGState()
    ctx.saveGState()
    sun.addClip()
    NSGradient(colors: [color(1.00, 0.18, 0.59), color(1.00, 0.54, 0.00), color(1.00, 0.85, 0.15)])!.draw(in: sunRect, angle: 90)
    // Gaps across the lower half, widening downward
    var y = sunRect.midY
    var gap = s * 0.004
    color(0.30, 0.07, 0.36).setFill()
    while y > sunRect.minY {
        NSBezierPath(rect: NSRect(x: sunRect.minX, y: y - gap, width: sunRect.width, height: gap)).fill()
        y -= gap + s * 0.022
        gap += s * 0.004
    }
    ctx.restoreGState()

    // Floor below the horizon with a perspective grid
    NSGradient(colors: [color(0.12, 0.02, 0.22), color(0.03, 0.0, 0.08)])!
        .draw(in: NSRect(x: body.minX, y: body.minY, width: body.width, height: horizon - body.minY), angle: -90)
    let gridColor = color(1.00, 0.18, 0.59, 0.9)
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: s * 0.012, color: gridColor.cgColor)
    gridColor.setStroke()
    let vanishing = CGPoint(x: body.midX, y: horizon + body.height * 0.5)
    for i in 0...12 {
        let x = body.minX - body.width * 0.6 + body.width * 2.2 * CGFloat(i) / 12
        let t = (horizon - body.minY) / (vanishing.y - body.minY)
        let line = NSBezierPath()
        line.move(to: CGPoint(x: x, y: body.minY))
        line.line(to: CGPoint(x: x + (vanishing.x - x) * t, y: horizon))
        line.lineWidth = max(0.5, s * 0.004)
        line.stroke()
    }
    var gy = body.minY
    var step = (horizon - body.minY) * 0.34
    while gy < horizon && step > s * 0.004 { // the gaps shrink toward the horizon and never reach it
        let line = NSBezierPath()
        line.move(to: CGPoint(x: body.minX, y: gy))
        line.line(to: CGPoint(x: body.maxX, y: gy))
        line.lineWidth = max(0.5, s * 0.004)
        line.stroke()
        gy += step
        step *= 0.6
    }
    // Horizon line
    color(1.0, 0.6, 0.85).setStroke()
    let horizonLine = NSBezierPath()
    horizonLine.move(to: CGPoint(x: body.minX, y: horizon))
    horizonLine.line(to: CGPoint(x: body.maxX, y: horizon))
    horizonLine.lineWidth = max(1, s * 0.006)
    horizonLine.stroke()
    ctx.restoreGState()

    // Three neon faders in front: thin tubes with glowing knobs (cyan, pink, yellow)
    let trackHeight = s * 0.50
    let bottom = (s - trackHeight) / 2 - s * 0.01
    let knobs: [(CGFloat, NSColor)] = [(0.70, color(0.00, 0.94, 1.00)), (0.38, color(1.00, 0.18, 0.59)), (0.56, color(1.00, 0.83, 0.10))]
    for (index, (position, neon)) in knobs.enumerated() {
        let x = s * (0.32 + CGFloat(index) * 0.18)
        ctx.saveGState()
        ctx.setShadow(offset: .zero, blur: s * 0.02, color: neon.cgColor)
        let tube = NSBezierPath()
        tube.move(to: CGPoint(x: x, y: bottom))
        tube.line(to: CGPoint(x: x, y: bottom + trackHeight))
        tube.lineWidth = max(1, s * 0.012)
        tube.lineCapStyle = .round
        neon.withAlphaComponent(0.85).setStroke()
        tube.stroke()

        let knobSize = s * 0.10
        let knobY = bottom + trackHeight * position
        let knob = NSBezierPath(ovalIn: NSRect(x: x - knobSize / 2, y: knobY - knobSize / 2, width: knobSize, height: knobSize))
        ctx.setShadow(offset: .zero, blur: s * 0.04, color: neon.cgColor)
        NSColor.white.setFill()
        knob.fill()
        neon.setStroke()
        knob.lineWidth = max(1, s * 0.016)
        knob.stroke()
        ctx.restoreGState()
    }

    ctx.restoreGState() // body clip

    // Neon rim
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: s * 0.02, color: color(0.0, 0.94, 1.0, 0.8).cgColor)
    let rim = NSBezierPath(roundedRect: body.insetBy(dx: s * 0.008, dy: s * 0.008), xRadius: radius * 0.95, yRadius: radius * 0.95)
    rim.lineWidth = max(1, s * 0.008)
    color(0.0, 0.94, 1.0, 0.75).setStroke()
    rim.stroke()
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
