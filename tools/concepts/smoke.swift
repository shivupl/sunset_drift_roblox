// Keys a cloud of smoke painted on black into a cut-out: the store's PASSES,
// whose 2x CASH smoke is layers that move (the owner, 2026-11-19: "animate
// the purple smoke/car when u click a little").
//
//   swift tools/concepts/smoke.swift in.png out.png [lo hi] [max side]
//
// A pixel's alpha is how bright its brightest channel is, from `lo` (clear,
// default 0.05) to `hi` (solid, default 0.38), so the cloud's lit body is
// solid and its wisps thin out. A pixel under `hi` was painted darker only
// because black showed through it, so its colour is raised toward a bright
// 0.8 at its own hue, the more the clearer it is: no dark rim. Trimmed to what is drawn, longest side `max side`
// (default 1024). Prints the trimmed box in the picture, for the layout.
import AppKit
import CoreGraphics

let a = CommandLine.arguments
guard a.count >= 3 else { fatalError("usage: in out [lo hi] [max side]") }
let lo = a.count > 4 ? Double(a[3])! : 0.05, hi = a.count > 4 ? Double(a[4])! : 0.38
let side = a.count > 5 ? Int(a[5])! : 1024
let edge = 0.8
guard let img = NSImage(contentsOfFile: a[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil) else { fatalError("cannot read \(a[1])") }
let w = img.width, h = img.height
var px = [UInt8](repeating: 0, count: w * h * 4)
let sp = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: sp,
                    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
var out = [UInt8](repeating: 0, count: w * h * 4)
var x0 = w, y0 = h, x1 = 0, y1 = 0
for y in 0..<h {
    for x in 0..<w {
        let i = (y * w + x) * 4
        let r = Double(px[i]) / 255, g = Double(px[i + 1]) / 255, b = Double(px[i + 2]) / 255
        let m = max(r, max(g, b))
        var t = min(1, max(0, (m - lo) / (hi - lo)))
        t = t * t * (3 - 2 * t)
        // (Raised toward `edge`, not to `hi`: at `hi` the rim was a dark
        // line round the cloud against a bright sky. The clearer the pixel,
        // the nearer `edge`; a solid pixel keeps its own shading.)
        let k = m < hi && m > 0.001 ? (edge * (1 - t) + m * t) / m : 1
        // Premultiplied, as the context below wants it.
        out[i] = UInt8(min(255, r * k * t * 255)); out[i + 1] = UInt8(min(255, g * k * t * 255))
        out[i + 2] = UInt8(min(255, b * k * t * 255)); out[i + 3] = UInt8(t * 255)
        if t > 0.03 { x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y) }
    }
}
let whole = CGContext(data: &out, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: sp,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()!
let pad = 6
x0 = max(0, x0 - pad); y0 = max(0, y0 - pad); x1 = min(w - 1, x1 + pad); y1 = min(h - 1, y1 + pad)
let cut = whole.cropping(to: CGRect(x: x0, y: y0, width: x1 - x0 + 1, height: y1 - y0 + 1))!
let k = min(1, Double(side) / Double(max(cut.width, cut.height)))
let ow = Int(Double(cut.width) * k), oh = Int(Double(cut.height) * k)
let o = CGContext(data: nil, width: ow, height: oh, bitsPerComponent: 8, bytesPerRow: 0, space: sp,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
o.interpolationQuality = .high
o.draw(cut, in: CGRect(x: 0, y: 0, width: ow, height: oh))
try! NSBitmapImageRep(cgImage: o.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
print("\(a[2]): \(ow)x\(oh), box \(x0),\(y0) \(x1 - x0 + 1)x\(y1 - y0 + 1) of \(w)x\(h)")
