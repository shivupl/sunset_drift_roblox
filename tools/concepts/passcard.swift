// The store's PASSES cards as built to the owner's pick, Passes H
// (store9/passes_h_breakout): a leaning poster card, its sides leaning as the
// store's banner does (40 over 298). Roblox cannot clip to a slant, so the
// card's fill, its outline and its painting are uploaded already cut.
//
//   swift tools/concepts/passcard.swift shape outDir prefix
//       <prefix>_fill.png, <prefix>_edge.png: the card white, and its outline
//   swift tools/concepts/passcard.swift scene in.png out.png <x> <y> <w> <h>
//       the band of a painting (measured from its top left) across the card's
//       top `art` of its height, fading out over its last `fade`, cut to the
//       card
//
// The card is 1024 x 912 (the concept's 618 x 492 with its lean), leaning
// 122 px, corners 18 px, outline 6 px. Make.art.passCard* and PassPoster's
// shares are these.
import AppKit
import CoreGraphics

let a = CommandLine.arguments
let w = 1024.0, h = 912.0, lean = h * 40.0 / 298.0, r = 18.0, line = 6.0
let art = 0.60, fade = 0.16
let sp = CGColorSpaceCreateDeviceRGB()
func shape(inset i: Double) -> CGPath {
    // CoreGraphics' origin is bottom left: the top edge sits to the right.
    let p = [CGPoint(x: i, y: i), CGPoint(x: w - lean - i, y: i), CGPoint(x: w - i, y: h - i), CGPoint(x: lean + i, y: h - i)]
    let path = CGMutablePath()
    path.move(to: CGPoint(x: (p[0].x + p[1].x) / 2, y: i))
    for k in 1...4 { path.addArc(tangent1End: p[k % 4], tangent2End: p[(k + 1) % 4], radius: r) }
    path.closeSubpath()
    return path
}
func canvas() -> CGContext {
    CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0, space: sp,
              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func save(_ ctx: CGContext, _ path: String) {
    try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
    print(path)
}
guard a.count >= 4 else { fatalError("usage: shape outDir prefix | scene in out x y w h") }
if a[1] == "shape" {
    let fill = canvas()
    fill.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    fill.addPath(shape(inset: 0)); fill.fillPath()
    save(fill, a[2] + "/" + a[3] + "_fill.png")
    let edge = canvas()
    edge.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    edge.setLineWidth(line)
    edge.addPath(shape(inset: line / 2)); edge.strokePath()
    save(edge, a[2] + "/" + a[3] + "_edge.png")
} else {
    guard a.count >= 8, let bx = Int(a[4]), let by = Int(a[5]), let bw = Int(a[6]), let bh = Int(a[7]),
          let src = NSImage(contentsOfFile: a[2])?.cgImage(forProposedRect: nil, context: nil, hints: nil),
          let band = src.cropping(to: CGRect(x: bx, y: by, width: bw, height: bh)) else { fatalError("cannot read or crop") }
    let c = canvas()
    c.interpolationQuality = .high
    c.addPath(shape(inset: 0)); c.clip()
    let top = h * art
    // The painting fades out toward its foot: a mask white above, falling to
    // clear over the last `fade` of the card's height.
    let mask = CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0,
                         space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceGray(),
                          colors: [CGColor(gray: 1, alpha: 1), CGColor(gray: 1, alpha: 1), CGColor(gray: 0, alpha: 1)] as CFArray,
                          locations: [0, CGFloat((art - fade) / art), 1])!
    mask.setFillColor(CGColor(gray: 0, alpha: 1)); mask.fill(CGRect(x: 0, y: 0, width: w, height: h))
    mask.drawLinearGradient(grad, start: CGPoint(x: 0, y: h), end: CGPoint(x: 0, y: h - top), options: [])
    c.clip(to: CGRect(x: 0, y: 0, width: w, height: h), mask: mask.makeImage()!)
    c.draw(band, in: CGRect(x: 0, y: h - top, width: w, height: top))
    save(c, a[3])
}
