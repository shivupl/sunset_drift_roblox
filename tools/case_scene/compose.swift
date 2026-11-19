// compose out W H r g b  img x y w h  -> canvas filled with rgb, image drawn at (x,y,w,h) top-left origin
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments
let W = Int(a[2])!, H = Int(a[3])!
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.setFillColor(red: CGFloat(Double(a[4])!), green: CGFloat(Double(a[5])!), blue: CGFloat(Double(a[6])!), alpha: 1)
ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[7]) as CFURL, nil)!
let img = CGImageSourceCreateImageAtIndex(src, 0, nil)!
let x = Double(a[8])!, y = Double(a[9])!, w = Double(a[10])!, h = Double(a[11])!
ctx.interpolationQuality = .high
ctx.draw(img, in: CGRect(x: x, y: Double(H) - y - h, width: w, height: h))
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
