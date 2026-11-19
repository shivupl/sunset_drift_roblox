import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let W = 64; var buf = [UInt8](repeating: 0, count: W*W*4)
for j in 0..<W { for i in 0..<W { let x = (Double(i)+0.5)/Double(W)*2-1, y = (Double(j)+0.5)/Double(W)*2-1; let d = sqrt(x*x+y*y)
  let a = max(0, 1-d); let v = pow(a, 2.2); let k = (j*W+i)*4; let c = UInt8(255*v); buf[k]=c; buf[k+1]=c; buf[k+2]=c; buf[k+3]=c }}
let ctx = CGContext(data: &buf, width: W, height: W, bitsPerComponent: 8, bytesPerRow: W*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
