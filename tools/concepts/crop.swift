// Cuts a box out of a picture, measured from its top left corner.
//
//   swift tools/concepts/crop.swift in.png out.png <x> <y> <w> <h> [max side]
//
// For lifting one part of a concept (its hero scene, a card) to send back as
// a reference, or to compare with a screenshot. `sips -c` crops about the
// middle and its --cropOffset did not behave as documented (2026-11-12).
import AppKit
import CoreGraphics

let a = CommandLine.arguments
guard a.count >= 7, let x = Int(a[3]), let y = Int(a[4]), let w = Int(a[5]), let h = Int(a[6]) else {
    fatalError("usage: in out x y w h [max side]")
}
guard let src = NSImage(contentsOfFile: a[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    fatalError("cannot read \(a[1])")
}
// CGImage.cropping measures from the top left already.
guard var cut = src.cropping(to: CGRect(x: x, y: y, width: w, height: h)) else { fatalError("box outside the picture") }
if a.count > 7, let side = Int(a[7]), max(cut.width, cut.height) > side {
    let k = Double(side) / Double(max(cut.width, cut.height))
    let nw = Int(Double(cut.width) * k), nh = Int(Double(cut.height) * k)
    let ctx = CGContext(data: nil, width: nw, height: nh, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.interpolationQuality = .high
    ctx.draw(cut, in: CGRect(x: 0, y: 0, width: nw, height: nh))
    cut = ctx.makeImage()!
}
let rep = NSBitmapImageRep(cgImage: cut)
let isJpeg = a[2].lowercased().hasSuffix(".jpg") || a[2].lowercased().hasSuffix(".jpeg")
let data = isJpeg ? rep.representation(using: .jpeg, properties: [.compressionFactor: 0.9]) : rep.representation(using: .png, properties: [:])
try! data!.write(to: URL(fileURLWithPath: a[2]))
print("\(cut.width)x\(cut.height) -> \(a[2])")
