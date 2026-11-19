import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let W = 1024, H = 64, N = 16
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
for i in 0..<N { let v = CGFloat(i*17)/255; ctx.setFillColor(red: v, green: v, blue: v, alpha: 1); ctx.fill(CGRect(x: i*W/N, y: 0, width: W/N, height: H)) }
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
