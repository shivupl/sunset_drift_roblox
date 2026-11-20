// Draws a slanted block that leans as the store's banner does (40 px over
// 298, 7.6 degrees), for a 3-slice: the blocks that stand in the banner's
// corners and the button on its opened panel. Make.slant's block leans 13
// degrees, so one laid in the banner's corner left a wedge between its side
// and the banner's (the owner, 2026-11-19: "generally edges alignment needs
// to be improved"). Each corner has its own radius, so a block's outer corner
// can be the banner's own and its sides on the banner's edges stay square.
//
//   swift tools/concepts/chip.swift out.png <tl> <tr> <br> <bl> [<lean> <over>]
//
// 512 x 256, white, leaning 256 * 40 / 298 px over its height; or, with the
// last two given, 256 * lean / over (the PLATES poster leans 36 over 800,
// 2.6 degrees: `chip_poster_button.png` is `20 20 20 20 36 800`). Radii in
// pixels of this picture, corners named as seen (top left first, clockwise).
// Slice it at Rect(cap, 127, 512 - cap, 129), cap = the lean plus the largest
// radius plus a few pixels (Make.art.chip*).
import AppKit

let a = CommandLine.arguments
guard a.count >= 6, let tl = Double(a[2]), let tr = Double(a[3]), let br = Double(a[4]), let bl = Double(a[5]) else {
    fatalError("usage: out tl tr br bl")
}
let w = 512.0, h = 256.0
let lean = a.count >= 8 ? h * Double(a[6])! / Double(a[7])! : h * 40.0 / 298.0
let ctx = CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
// CoreGraphics' origin is bottom left: the top edge sits to the right.
// Seen corners: bottom left, bottom right, top right, top left.
let p = [CGPoint(x: 0, y: 0), CGPoint(x: w - lean, y: 0), CGPoint(x: w, y: h), CGPoint(x: lean, y: h)]
let r = [bl, br, tr, tl]
let path = CGMutablePath()
path.move(to: CGPoint(x: (p[0].x + p[1].x) / 2, y: 0))
for i in 1...4 { path.addArc(tangent1End: p[i % 4], tangent2End: p[(i + 1) % 4], radius: r[i % 4]) }
path.closeSubpath()
ctx.addPath(path); ctx.fillPath()
try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[1]))
print(a[1])
