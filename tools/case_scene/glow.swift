// glow out W H falloff : white, alpha a soft gaussian ellipse filling the frame
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments; let W = Int(a[2])!, H = Int(a[3])!, k = Double(a[4])!
var buf = [UInt8](repeating: 0, count: W*H*4)
for j in 0..<H { for i in 0..<W { let x = (Double(i)+0.5)/Double(W)*2-1, y = (Double(j)+0.5)/Double(H)*2-1
  let d2 = x*x + y*y; var al = exp(-d2*k); al *= max(0, 1 - pow(d2, 4)) // to zero at the rim
  let v = UInt8(min(255, al*255)); let q = (j*W+i)*4; buf[q]=v; buf[q+1]=v; buf[q+2]=v; buf[q+3]=v }}
let ctx = CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
