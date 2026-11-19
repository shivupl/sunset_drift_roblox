// slant out W H lean radius : white parallelogram leaning right (top edge shifted right by `lean` px), rounded corners
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments
let W = Int(a[2])!, H = Int(a[3])!; let lean = Double(a[4])!, r = Double(a[5])!
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let pad = 2.0
// CG origin bottom-left: bottom edge from x=pad to W-lean-pad, top edge from lean+pad to W-pad
let bl = CGPoint(x: pad, y: pad), br = CGPoint(x: Double(W) - lean - pad, y: pad)
let tr = CGPoint(x: Double(W) - pad, y: Double(H) - pad), tl = CGPoint(x: lean + pad, y: Double(H) - pad)
let p = CGMutablePath()
let mid = CGPoint(x: (bl.x + br.x) / 2, y: pad)
p.move(to: mid)
p.addArc(tangent1End: br, tangent2End: tr, radius: r)
p.addArc(tangent1End: tr, tangent2End: tl, radius: r)
p.addArc(tangent1End: tl, tangent2End: bl, radius: r)
p.addArc(tangent1End: bl, tangent2End: br, radius: r)
p.closeSubpath()
ctx.setFillColor(red: 1, green: 1, blue: 1, alpha: 1); ctx.addPath(p); ctx.fillPath()
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
