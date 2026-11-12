// Draws the UI's slanted block: a flat white parallelogram leaning right,
// its corners barely rounded, for a 9-slice (Make.art.slant). Flat and crisp
// as the picked concepts' blocks, tabs and buttons are (2026-11-12); the
// shape before it was rounded and shaded like a raised button.
//
//   swift tools/concepts/slant.swift out.png
//
// 512 x 256, leaning 60 px over its height (13 degrees), corners 9 px.
// Slice it at Rect(78, 127, 434, 129).
import AppKit
let w = 512.0, h = 256.0, lean = 60.0, r = 9.0
let ctx = CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
// CoreGraphics' origin is bottom left: the top edge sits to the right.
let p = [CGPoint(x: 0, y: 0), CGPoint(x: w - lean, y: 0), CGPoint(x: w, y: h), CGPoint(x: lean, y: h)]
let path = CGMutablePath()
path.move(to: CGPoint(x: (p[0].x + p[1].x) / 2, y: 0))
for i in 1...4 { path.addArc(tangent1End: p[i % 4], tangent2End: p[(i + 1) % 4], radius: r) }
path.closeSubpath()
ctx.addPath(path); ctx.fillPath()
try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
