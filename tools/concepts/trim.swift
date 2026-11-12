// Trims a cut-out PNG to what is drawn in it, and optionally whitens it.
//
//   swift tools/concepts/trim.swift in.png out.png <max side> [white]
//
// A generated icon comes back small in the middle of a 1024 square, in
// whatever gold the model chose. This crops to the alpha's bounding box (plus
// a 4% margin), scales the longest side to <max side>, and with `white` sets
// every pixel's colour to white keeping its alpha, so Roblox tints it from
// the Theme (ImageColor3) like the other UI art.
import AppKit
import CoreGraphics

let a = CommandLine.arguments
guard a.count >= 4, let side = Int(a[3]) else { fatalError("usage: in out side [white]") }
let white = a.count > 4 && a[4] == "white"
guard let src = NSImage(contentsOfFile: a[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil) else { fatalError("cannot read \(a[1])") }
let w = src.width, h = src.height
let space = CGColorSpaceCreateDeviceRGB()
let info = CGImageAlphaInfo.premultipliedLast.rawValue
var px = [UInt8](repeating: 0, count: w * h * 4)
let ctx = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: space, bitmapInfo: info)!
ctx.draw(src, in: CGRect(x: 0, y: 0, width: w, height: h))
var x0 = w, y0 = h, x1 = 0, y1 = 0
for y in 0..<h { for x in 0..<w {
    let i = (y * w + x) * 4
    let alpha = px[i + 3]
    if alpha > 12 { x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y) }
    if white { px[i] = alpha; px[i + 1] = alpha; px[i + 2] = alpha } // premultiplied white
} }
let pad = Int(Double(max(x1 - x0, y1 - y0)) * 0.04)
x0 = max(0, x0 - pad); y0 = max(0, y0 - pad); x1 = min(w - 1, x1 + pad); y1 = min(h - 1, y1 + pad)
let full = ctx.makeImage()!
let crop = full.cropping(to: CGRect(x: x0, y: y0, width: x1 - x0 + 1, height: y1 - y0 + 1))!
let scale = Double(side) / Double(max(crop.width, crop.height))
let ow = max(1, Int(Double(crop.width) * scale)), oh = max(1, Int(Double(crop.height) * scale))
let out = CGContext(data: nil, width: ow, height: oh, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: info)!
out.interpolationQuality = .high
out.draw(crop, in: CGRect(x: 0, y: 0, width: ow, height: oh))
let rep = NSBitmapImageRep(cgImage: out.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
print("\(a[2]) \(ow)x\(oh)")
