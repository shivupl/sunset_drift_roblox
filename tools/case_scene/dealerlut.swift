// dealerlut in out (DealerRoom: the showroom's curve and tint) : per-channel inverse of the measured in-game tone curve for unlit SurfaceGuis (ExposureCompensation -0.3, the case's grade)
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
// wanted display value -> value to store (measured 2026-11-18 in the dealership's floor look, unlit panel: stored 51,68,85,102,119,136,153,170,187,204,221,238,255 showed 12,36,63,90,116,140,162,180,196,210,221,231,239; below 40 shows black)
let pts: [(Double, Double)] = [(0,34),(12,51),(36,68),(63,85),(90,102),(116,119),(140,136),(162,153),(180,170),(196,187),(210,204),(221,221),(231,238),(239,255),(255,255)]
func inv(_ o: Double) -> Double { for k in 1..<pts.count { if o <= pts[k].0 { let (a,b) = (pts[k-1], pts[k]); return a.1 + (o-a.0)/(b.0-a.0)*(b.1-a.1) } }; return 255 }
var table = [UInt8](repeating: 0, count: 256); for v in 0..<256 { table[v] = UInt8(min(255, max(0, inv(Double(v)).rounded()))) }
let a = CommandLine.arguments
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let w = im.width, h = im.height; var buf = [UInt8](repeating: 0, count: w*h*4)
let c = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.draw(im, in: CGRect(x: 0, y: 0, width: w, height: h))
let sat = Double(a.count > 3 ? a[3] : "1.0")!
// the showroom's two grades tint R 0.988, G 0.938, B 0.931: undone first
let gain = [1/0.988, 1/0.938, 1/0.931]
for i in stride(from: 0, to: buf.count, by: 4) {
  let r = Double(buf[i]), g = Double(buf[i+1]), b = Double(buf[i+2]); let y = 0.299*r + 0.587*g + 0.114*b
  let rr = [r, g, b].enumerated().map { min(255, max(0, (y + ($0.element - y) * sat) * gain[$0.offset])) }
  for k in 0..<3 { buf[i+k] = table[Int(rr[k].rounded())] }
}
let out = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, out.makeImage()!, nil); CGImageDestinationFinalize(dst)
