// Turns a plain picture of the game into an App Store screenshot: coloured background, headline, framed screen.
// compose <in.png> <out.jpg> <width> <height> <top colour> <bottom colour> <headline, | for a new line>
import AppKit

let a = CommandLine.arguments
guard a.count == 8, let shot = NSImage(contentsOfFile: a[1]), let W = Double(a[3]), let H = Double(a[4]) else { fatalError("see the usage line") }
func colour(_ hex: String) -> NSColor {
    let n = Int(hex, radix: 16)!
    return NSColor(srgbRed: CGFloat(n >> 16) / 255, green: CGFloat(n >> 8 & 255) / 255, blue: CGFloat(n & 255) / 255, alpha: 1)
}
let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
ctx.interpolationQuality = .high
NSGradient(starting: colour(a[5]), ending: colour(a[6]))!.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -90)
NSColor.white.withAlphaComponent(0.10).setFill()
for (x, y, r) in [(0.06, 0.93, 0.16), (0.97, 0.83, 0.11), (0.02, 0.42, 0.09), (0.99, 0.20, 0.15)] {
    NSBezierPath(ovalIn: NSRect(x: x * W - r * W, y: y * H - r * W, width: 2 * r * W, height: 2 * r * W)).fill()
}

// the game's screen
let rep = shot.representations[0], aspect = Double(rep.pixelsHigh) / Double(rep.pixelsWide)
let bottom = W * 0.055, room = H * 0.80 - bottom
let h = min(room, W * 0.86 * aspect), w = h / aspect
let frame = NSRect(x: (W - w) / 2, y: bottom, width: w, height: h), radius = w * (aspect > 1.7 ? 0.11 : 0.035), edge = w * 0.022
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -W * 0.012), blur: W * 0.04, color: NSColor.black.withAlphaComponent(0.45).cgColor)
NSColor.white.setFill()
NSBezierPath(roundedRect: frame.insetBy(dx: -edge, dy: -edge), xRadius: radius + edge, yRadius: radius + edge).fill()
ctx.restoreGState()
ctx.saveGState()
NSBezierPath(roundedRect: frame, xRadius: radius, yRadius: radius).addClip()
shot.draw(in: frame)
ctx.restoreGState()

// the headline, as large as fits
let text = a[7].replacingOccurrences(of: "|", with: "\n"), top = frame.maxY + edge
let style = NSMutableParagraphStyle(); style.alignment = .center; style.lineHeightMultiple = 0.92
var size = W * 0.115, line = NSAttributedString()
while true {
    let base = NSFont.systemFont(ofSize: size, weight: .black)
    let font = NSFont(descriptor: base.fontDescriptor.withDesign(.rounded)!, size: size)!
    let shadow = NSShadow(); shadow.shadowColor = NSColor.black.withAlphaComponent(0.35); shadow.shadowOffset = NSSize(width: 0, height: -size * 0.05); shadow.shadowBlurRadius = size * 0.08
    line = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: NSColor.white, .paragraphStyle: style, .shadow: shadow])
    if line.size().width <= W * 0.9 && line.size().height <= (H - top) * 0.84 { break }
    size *= 0.97
}
let ts = line.size()
line.draw(in: NSRect(x: 0, y: top + (H - top - ts.height) / 2, width: W, height: ts.height))

let jpeg = NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .jpeg, properties: [.compressionFactor: 0.93])!
try! jpeg.write(to: URL(fileURLWithPath: a[2]))
