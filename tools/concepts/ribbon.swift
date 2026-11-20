// Cuts a painting to stand on the near end of a slanted bar (MY CARS' bar,
// concept mycars_h_bar_panorama): a crop of the picture, scaled, its LEFT side
// cut to the lean every block in the UI has (60 in 256) with the panel's small
// corners (22 in 1000), its right side left square. The bar's dark panel shows
// past the painting's right end, where the screen fades it out with a
// UIGradient (so one picture serves a bar of any length).
//
//   swift tools/concepts/ribbon.swift in.png out.png <x> <y> <w> <h> <outW> <outH>
//
// x, y, w, h: the crop in the source's pixels, from its top left.
import AppKit

let a = CommandLine.arguments
guard a.count >= 9, let src = NSImage(contentsOfFile: a[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    fatalError("usage: in out x y w h outW outH")
}
let n = a[3...8].map { Double($0)! }
guard let crop = src.cropping(to: CGRect(x: n[0], y: n[1], width: n[2], height: n[3])) else { fatalError("crop") }
let w = n[4], h = n[5], lean = h * 60.0 / 256.0, r = h * 22.0 / 1000.0
let ctx = CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.interpolationQuality = .high
// CoreGraphics' origin is bottom left: the top edge sits to the right.
let path = CGMutablePath()
path.move(to: CGPoint(x: w, y: 0))
path.addLine(to: CGPoint(x: w, y: h))
path.addArc(tangent1End: CGPoint(x: lean, y: h), tangent2End: CGPoint(x: 0, y: 0), radius: r)
path.addArc(tangent1End: CGPoint(x: 0, y: 0), tangent2End: CGPoint(x: w, y: 0), radius: r)
path.closeSubpath()
ctx.addPath(path); ctx.clip()
ctx.draw(crop, in: CGRect(x: 0, y: 0, width: w, height: h))
try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
print(a[2])
