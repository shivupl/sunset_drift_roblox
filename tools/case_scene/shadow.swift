// soft contact shadow: black, alpha = smooth falloff of a rounded box (W H inner-half-x inner-half-y blur)
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let W = 512, H = 256
let buf = UnsafeMutablePointer<UInt8>.allocate(capacity: W*H*4)
let hx = 0.36, hy = 0.30, blur = 0.13
for j in 0..<H { for i in 0..<W {
  let x = (Double(i)+0.5)/Double(W)*2-1, y = (Double(j)+0.5)/Double(H)*2-1
  let dx = max(abs(x)-hx, 0)/(1-hx), dy = max(abs(y)-hy, 0)/(1-hy)
  let d = sqrt(dx*dx+dy*dy)
  let t = max(0, min(1, 1 - d/(blur/0.5)))
  let a = t*t*(3-2*t)
  let k = (j*W+i)*4; buf[k]=0; buf[k+1]=0; buf[k+2]=0; buf[k+3]=UInt8(a*255)
}}
let ctx = CGContext(data: buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
