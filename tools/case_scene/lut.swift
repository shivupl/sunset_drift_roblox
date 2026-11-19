// lut in out : per-channel inverse of the measured in-game tone curve for unlit SurfaceGuis (ExposureCompensation -0.3, the case's grade)
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
// wanted display value -> value to store (measured 2026-11-18 with Case_Color brightness 0.03, saturation -0.2: stored 17,34,51,68,85,102,119,136,153,170,187,204,221,238,255 showed 3,12,26,45,65,86,108,128,147,164,179,192,204,213,221)
let pts: [(Double, Double)] = [(0,12),(3,17),(12,34),(26,51),(45,68),(65,85),(86,102),(108,119),(128,136),(147,153),(164,170),(179,187),(192,204),(204,221),(213,238),(221,255),(255,255)]
func inv(_ o: Double) -> Double { for k in 1..<pts.count { if o <= pts[k].0 { let (a,b) = (pts[k-1], pts[k]); return a.1 + (o-a.0)/(b.0-a.0)*(b.1-a.1) } }; return 255 }
var table = [UInt8](repeating: 0, count: 256); for v in 0..<256 { table[v] = UInt8(min(255, max(0, inv(Double(v)).rounded()))) }
let a = CommandLine.arguments
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let w = im.width, h = im.height; var buf = [UInt8](repeating: 0, count: w*h*4)
let c = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.draw(im, in: CGRect(x: 0, y: 0, width: w, height: h))
// pre-saturate by 1 / (1 - 0.2): the case's grade takes saturation down by 0.2
let sat = Double(a.count > 3 ? a[3] : "1.25")!
for i in stride(from: 0, to: buf.count, by: 4) {
  let r = Double(buf[i]), g = Double(buf[i+1]), b = Double(buf[i+2]); let y = 0.299*r + 0.587*g + 0.114*b
  let rr = [r, g, b].map { min(255, max(0, y + ($0 - y) * sat)) }
  for k in 0..<3 { buf[i+k] = table[Int(rr[k].rounded())] }
}
let out = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, out.makeImage()!, nil); CGImageDestinationFinalize(dst)
