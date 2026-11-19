// Cuts a picture into the store's slanted banner (TODAY's week set in the
// "push" layout, concept store_today_push_H): a parallelogram leaning right,
// its corners rounded. Roblox cannot clip to a slant, so the picture is
// uploaded already cut, with two white shapes of the same outline beside it:
// the fill (tinted with the set's colour as a wash) and the edge (tinted as
// its outline).
//
//   swift tools/concepts/banner.swift in.png outDir <x> <y> <w> <h>
//
// The box is the band of the picture the banner shows (measured from the top
// left). Writes banner_art.png, banner_mask.png, banner_edge.png, each
// 1024 x 298 (the concept's 775 x 225), leaning 40 px, corners 14 px.
//
// Another slanted shape (the store's PLATES poster, 2026-11-19) names its own
// size, lean, corner and file prefix after the box:
//
//   swift tools/concepts/banner.swift in.png outDir <x> <y> <w> <h> <W> <H> <lean> <radius> <prefix>
import AppKit

let a = CommandLine.arguments
guard a.count >= 7, let bx = Int(a[3]), let by = Int(a[4]), let bw = Int(a[5]), let bh = Int(a[6]) else {
    fatalError("usage: in outDir x y w h")
}
guard let src = NSImage(contentsOfFile: a[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil),
      let band = src.cropping(to: CGRect(x: bx, y: by, width: bw, height: bh)) else { fatalError("cannot read or crop \(a[1])") }
let own = a.count >= 12
let w = own ? Double(a[7])! : 1024.0, h = own ? Double(a[8])! : 298.0
let lean = own ? Double(a[9])! : 40.0, r = own ? Double(a[10])! : 14.0
let prefix = own ? a[11] : "banner"

func shape(inset: Double) -> CGPath {
    // CoreGraphics' origin is bottom left: the top edge sits to the right.
    let i = inset
    let p = [CGPoint(x: i, y: i), CGPoint(x: w - lean - i, y: i), CGPoint(x: w - i, y: h - i), CGPoint(x: lean + i, y: h - i)]
    let path = CGMutablePath()
    path.move(to: CGPoint(x: (p[0].x + p[1].x) / 2, y: i))
    for k in 1...4 { path.addArc(tangent1End: p[k % 4], tangent2End: p[(k + 1) % 4], radius: r) }
    path.closeSubpath()
    return path
}
func canvas() -> CGContext {
    CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0,
              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func save(_ ctx: CGContext, _ name: String) {
    let url = URL(fileURLWithPath: a[2]).appendingPathComponent(name)
    try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: url)
    print(url.path)
}

let art = canvas()
art.interpolationQuality = .high
art.addPath(shape(inset: 0)); art.clip()
art.draw(band, in: CGRect(x: 0, y: 0, width: w, height: h))
save(art, prefix + "_art.png")

let mask = canvas()
mask.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
mask.addPath(shape(inset: 0)); mask.fillPath()
save(mask, prefix + "_mask.png")

let edge = canvas()
edge.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
edge.setLineWidth(3)
edge.addPath(shape(inset: 1.5)); edge.strokePath()
save(edge, prefix + "_edge.png")
