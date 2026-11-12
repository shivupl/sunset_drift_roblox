// Lays pictures out in a grid on one sheet, for looking over a round of
// concepts at a glance (each cell `cellW` wide, the pictures' own shape).
//
//   swift tools/concepts/sheet.swift out.jpg <columns> <cellW> a.png b.png ...
import AppKit
import CoreGraphics

let a = CommandLine.arguments
guard a.count >= 5, let cols = Int(a[2]), let cellW = Int(a[3]) else { fatalError("usage: out columns cellW images...") }
let images: [CGImage] = a[4...].compactMap { NSImage(contentsOfFile: $0)?.cgImage(forProposedRect: nil, context: nil, hints: nil) }
guard let first = images.first else { fatalError("no pictures") }
let cellH = Int(Double(cellW) * Double(first.height) / Double(first.width))
let gap = 6
let rows = (images.count + cols - 1) / cols
let w = cols * cellW + (cols - 1) * gap
let h = rows * cellH + (rows - 1) * gap
let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.setFillColor(CGColor(red: 0.07, green: 0.05, blue: 0.1, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
ctx.interpolationQuality = .high
for (i, img) in images.enumerated() {
    let x = (i % cols) * (cellW + gap)
    // CoreGraphics measures from the bottom: the first row is the top one.
    let y = h - (i / cols) * (cellH + gap) - cellH
    ctx.draw(img, in: CGRect(x: x, y: y, width: cellW, height: cellH))
}
let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.85])!.write(to: URL(fileURLWithPath: a[1]))
print("\(images.count) pictures -> \(a[1]) \(w)x\(h)")
