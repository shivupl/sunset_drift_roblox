// Makes a picture taller by stretching its lowest rows downward, for a cut
// that needs more rows than the painting has where nothing will be seen of
// them (the store's opened set panel: its band starts lower in the painting
// so the car stands where the shut banner shows it, and the rows that adds
// lie under the panel's dark foot band). Stretched, not mirrored: a mirror
// turned the road's lines back on themselves, a V that showed faintly
// through the band.
//
//   swift tools/concepts/tall.swift in.png out.png <extra rows> <rows to stretch>
import AppKit

let a = CommandLine.arguments
guard a.count >= 5, let extra = Int(a[3]), let rows = Int(a[4]),
      let src = NSImage(contentsOfFile: a[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil),
      let foot = src.cropping(to: CGRect(x: 0, y: src.height - rows, width: src.width, height: rows)) else {
    fatalError("usage: in out extraRows rowsToStretch")
}
let w = src.width, h = src.height
let ctx = CGContext(data: nil, width: w, height: h + extra, bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.interpolationQuality = .high
// CoreGraphics' origin is bottom left: the picture stands at the top, its
// lowest rows drawn again over the foot, stretched to reach the new bottom.
ctx.draw(src, in: CGRect(x: 0, y: extra, width: w, height: h))
ctx.draw(foot, in: CGRect(x: 0, y: 0, width: w, height: rows + extra))
try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
print("\(w)x\(h + extra) -> \(a[2])")
