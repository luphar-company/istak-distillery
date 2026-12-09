// Renders the app icon (1024×1024) from assets/logo.png.
// Usage: swift tool/make_icon.swift assets/logo.png assets/icon/icon.png
import AppKit

let args = CommandLine.arguments
let src = NSImage(contentsOfFile: args[1])!
let out = args[2]
let size = 1024.0

guard let cg = src.cgImage(forProposedRect: nil, context: nil, hints: nil) else { fatalError("logo") }
// Keep only the "ISTAK" wordmark (top ~62% of the logo), dropping "DISTILLERY".
let crop = cg.cropping(to: CGRect(x: 0, y: 0, width: cg.width, height: Int(Double(cg.height) * 0.62)))!

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
let ctx = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.current = ctx
let c = ctx.cgContext

// Background: deep warm black with a soft glow from above.
let space = CGColorSpaceCreateDeviceRGB()
c.setFillColor(CGColor(red: 0.043, green: 0.043, blue: 0.047, alpha: 1))
c.fill(CGRect(x: 0, y: 0, width: size, height: size))
let glow = CGGradient(colorsSpace: space, colors: [
    CGColor(red: 0.22, green: 0.20, blue: 0.18, alpha: 1),
    CGColor(red: 0.043, green: 0.043, blue: 0.047, alpha: 1),
] as CFArray, locations: [0, 1])!
c.drawRadialGradient(glow, startCenter: CGPoint(x: size / 2, y: size * 0.62), startRadius: 0,
                     endCenter: CGPoint(x: size / 2, y: size * 0.62), endRadius: size * 0.7, options: [])

// Wordmark, centred, 62% of the icon width.
let w = size * 0.62
let h = w * Double(crop.height) / Double(crop.width)
c.draw(crop, in: CGRect(x: (size - w) / 2, y: size / 2 - h / 2 + 18, width: w, height: h))

// Thin copper rule under it.
c.setFillColor(CGColor(red: 0.878, green: 0.647, blue: 0.467, alpha: 0.9))
c.fill(CGRect(x: size / 2 - 70, y: size / 2 - h / 2 - 40, width: 140, height: 3))

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
