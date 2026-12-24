// Renders the French-flag app icon into an .iconset folder: swift make_icon.swift <out.iconset>
import Cocoa

let out = CommandLine.arguments[1]
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)

let blue = NSColor(srgbRed: 0x00 / 255.0, green: 0x55 / 255.0, blue: 0xA4 / 255.0, alpha: 1)
let white = NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
let red = NSColor(srgbRed: 0xEF / 255.0, green: 0x41 / 255.0, blue: 0x35 / 255.0, alpha: 1)

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(px)
    // macOS icon grid: 824/1024 body, centered, ~22.5% corner radius, soft drop shadow
    let inset = s * 100 / 1024
    let body = NSRect(x: inset, y: inset + s * 0.01, width: s - 2 * inset, height: s - 2 * inset)
    let radius = body.width * 0.225
    let path = NSBezierPath(roundedRect: body, xRadius: radius, yRadius: radius)

    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
    shadow.shadowBlurRadius = s * 0.025
    shadow.shadowOffset = NSSize(width: 0, height: -s * 0.012)
    shadow.set()
    blue.setFill(); path.fill()
    NSGraphicsContext.restoreGraphicsState()

    NSGraphicsContext.saveGraphicsState()
    path.addClip()
    let w = body.width / 3
    for (i, c) in [blue, white, red].enumerated() {
        c.setFill()
        NSRect(x: body.minX + CGFloat(i) * w, y: body.minY, width: w + (i < 2 ? 1 : 0), height: body.height).fill()
    }
    // subtle top sheen
    NSGradient(colors: [NSColor.white.withAlphaComponent(0.18), NSColor.white.withAlphaComponent(0)])!
        .draw(in: NSRect(x: body.minX, y: body.midY, width: body.width, height: body.height / 2), angle: -90)
    NSGraphicsContext.restoreGraphicsState()

    NSColor.black.withAlphaComponent(0.15).setStroke()
    path.lineWidth = max(1, s / 512)
    path.stroke()
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(size)x\(size).png" : "icon_\(size)x\(size)@2x.png"
        try! render(size * scale).write(to: URL(fileURLWithPath: out + "/" + name))
    }
}
