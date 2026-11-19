// mask in out y0 x1 y1 x2 y2 ... : crop rows y0..end, keep only inside the polygon (source px), feathered
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let y0 = Int(a[3])!; var pts: [CGPoint] = []
var i = 4; while i + 1 < a.count { pts.append(CGPoint(x: Double(a[i])!, y: Double(a[i+1])!)); i += 2 }
let W = im.width, H = im.height - y0
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
// CG origin bottom-left: source y -> H - (y - y0)
let p = CGMutablePath(); p.addLines(between: pts.map { CGPoint(x: $0.x, y: Double(H) - ($0.y - Double(y0))) }); p.closeSubpath()
ctx.addPath(p); ctx.clip()
ctx.draw(im, in: CGRect(x: 0, y: 0, width: W, height: im.height))
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
