// The dark parts of the store's opened set panel (TODAY's week set after a
// tap, concept store8/set_c), as one white picture to tint: the plate behind
// the list of the set's items, down the panel's leading side and fading out
// toward the car, and the band along the foot that carries the price and
// BUY SET. Cut to the panel's slant, as tools/concepts/banner.swift cuts its
// painting, since Roblox cannot clip to one.
//
//   swift tools/concepts/panel_shade.swift out.png <W> <H> <lean> <radius>
//
// The shares below are StoreShelf's OPEN table: keep the two agreeing.
import AppKit

let a = CommandLine.arguments
guard a.count >= 6, let w = Double(a[2]), let h = Double(a[3]), let lean = Double(a[4]), let r = Double(a[5]) else {
    fatalError("usage: out W H lean radius")
}
// Of the height, from the top: the list's plate, then the foot's band.
let listTop = 0.235, listFoot = 0.815, footTop = 0.83
// Of the width: the plate starts this far in from the slanted side, is whole
// to `listSolid` and gone by `listEnd`.
let listIn = 0.012, listSolid = 0.46, listEnd = 0.66
let listAlpha = 0.82, footAlpha = 0.92

func shape(dx: Double) -> CGPath {
    // CoreGraphics' origin is bottom left: the top edge sits to the right.
    let p = [CGPoint(x: dx, y: 0), CGPoint(x: w - lean + dx, y: 0), CGPoint(x: w + dx, y: h), CGPoint(x: lean + dx, y: h)]
    let path = CGMutablePath()
    path.move(to: CGPoint(x: (p[0].x + p[1].x) / 2, y: 0))
    for k in 1...4 { path.addArc(tangent1End: p[k % 4], tangent2End: p[(k + 1) % 4], radius: r) }
    path.closeSubpath()
    return path
}
let space = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0,
                    space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
func white(_ alpha: Double) -> CGColor { CGColor(red: 1, green: 1, blue: 1, alpha: alpha) }

// The foot's band, to the shape's own edge.
ctx.saveGState()
ctx.addPath(shape(dx: 0)); ctx.clip()
ctx.setFillColor(white(footAlpha))
ctx.fill(CGRect(x: 0, y: 0, width: w, height: h * (1 - footTop)))
ctx.restoreGState()

// The list's plate: inside the shape moved in from the slanted side, between
// its top and foot, fading out along the width.
ctx.saveGState()
ctx.addPath(shape(dx: w * listIn)); ctx.clip()
ctx.addPath(shape(dx: 0)); ctx.clip()
let band = CGRect(x: 0, y: h * (1 - listFoot), width: w, height: h * (listFoot - listTop))
ctx.addPath(CGPath(roundedRect: band, cornerWidth: 6, cornerHeight: 6, transform: nil)); ctx.clip()
let fade = CGGradient(colorsSpace: space, colors: [white(listAlpha), white(listAlpha), white(0)] as CFArray,
                      locations: [0, CGFloat(listSolid / listEnd), 1])!
ctx.drawLinearGradient(fade, start: CGPoint(x: 0, y: 0), end: CGPoint(x: w * listEnd, y: 0), options: [])
ctx.restoreGState()

try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[1]))
print(a[1])
