// cutout in out x y w h radiusFrac outW outH : crop, scale, rounded-rect alpha
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let x = Int(a[3])!, y = Int(a[4])!, w = Int(a[5])!, h = Int(a[6])!, rf = Double(a[7])!, W = Int(a[8])!, H = Int(a[9])!
let crop = im.cropping(to: CGRect(x: x, y: y, width: w, height: h))!
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let r = rf * Double(W)
let path = CGPath(roundedRect: CGRect(x: 1, y: 1, width: W-2, height: H-2), cornerWidth: r, cornerHeight: r, transform: nil)
ctx.addPath(path); ctx.clip()
ctx.interpolationQuality = .high
ctx.draw(crop, in: CGRect(x: 0, y: 0, width: W, height: H))
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
