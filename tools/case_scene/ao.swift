// ao out : contact shadow for a box footprint. The image spans the footprint plus a margin;
// alpha is full under the footprint, then falls off fast (contact) with a long faint tail.
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let W = 640, H = 384
let fx = 0.80, fy = 0.66   // footprint as a fraction of the image (11.5 x 5.7 studs in 14.4 x 8.6)
var buf = [UInt8](repeating: 0, count: W*H*4)
for j in 0..<H { for i in 0..<W {
  let x = abs((Double(i)+0.5)/Double(W)*2-1), y = abs((Double(j)+0.5)/Double(H)*2-1)
  // distance outside the footprint, in units of the margin
  let dx = max(0, x - fx)/(1-fx), dy = max(0, y - fy)/(1-fy)
  let d = sqrt(dx*dx + dy*dy)
  let contact = exp(-d*d/0.025)          // tight dark ring at the base
  let tail = exp(-d*d/0.25) * 0.55        // softer wider falloff
  let a = min(1, max(contact, tail)) * (d > 1 ? max(0, 1 - (d-1)*4) : 1)
  let k = (j*W+i)*4; buf[k+3] = UInt8(a*255)
}}
let ctx = CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
