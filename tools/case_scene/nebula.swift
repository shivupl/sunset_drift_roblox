// nebula out : violet cloud glow for the box's open interior, edges fading
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let W = 512, H = 256
func hash(_ x: Int, _ y: Int) -> Double { var h = UInt32(truncatingIfNeeded: x &* 374761393 &+ y &* 668265263); h = (h ^ (h >> 13)) &* 1274126177; return Double(h & 0xffff) / 65535.0 }
func noise(_ x: Double, _ y: Double) -> Double { let xi = Int(floor(x)), yi = Int(floor(y)); let fx = x - floor(x), fy = y - floor(y)
  let u = fx*fx*(3-2*fx), v = fy*fy*(3-2*fy)
  let a = hash(xi,yi), b = hash(xi+1,yi), c = hash(xi,yi+1), d = hash(xi+1,yi+1)
  return a + (b-a)*u + (c-a)*v + (a-b-c+d)*u*v }
func fbm(_ x: Double, _ y: Double) -> Double { var s = 0.0, amp = 0.5, f = 1.0; for _ in 0..<5 { s += amp*noise(x*f, y*f); amp *= 0.5; f *= 2.1 }; return s }
var buf = [UInt8](repeating: 0, count: W*H*4)
for j in 0..<H { for i in 0..<W {
  let u = Double(i)/Double(W), v = Double(j)/Double(H)
  let n = fbm(u*6, v*3), m = fbm(u*3+5, v*1.5+2)
  let edge = min(u, 1-u, v*0.5/0.5, (1-v)) * 2  // 0 at the rim
  let fade = min(1, edge*3)
  let core = exp(-pow((u-0.5)/0.35, 2) - pow((v-0.5)/0.45, 2))
  let bright = max(0, min(1, (0.25 + 0.75*n) * (0.5 + 0.7*core)))
  // violet to blue with hot pink-white cores
  var r = 0.45 + 0.4*m, g = 0.22 + 0.25*n*n, b = 1.0
  r += bright > 0.8 ? (bright-0.8)*2.5 : 0; g += bright > 0.85 ? (bright-0.85)*3 : 0
  let al = bright * fade
  let q = (j*W+i)*4
  buf[q] = UInt8(min(1,r*al)*255); buf[q+1] = UInt8(min(1,g*al)*255); buf[q+2] = UInt8(min(1,b*al)*255); buf[q+3] = UInt8(al*255)
}}
let ctx = CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
