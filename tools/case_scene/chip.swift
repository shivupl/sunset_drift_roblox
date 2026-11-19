// chip in hi.png lo.png x y w h radiusFrac W H [preview.png r g b] :
// a polished metal pillow (the generated chrome swatch) split into what its gloss adds to any
// colour under it: `hi` is white where the chrome is bright (the lamp's reflection, the rim),
// `lo` is black where it is dark (the room it reflects), both cut to the rounded shape. Laid
// over a flat colour they turn it into that colour, polished. The optional preview shows it.
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let x = Int(a[4])!, y = Int(a[5])!, w = Int(a[6])!, h = Int(a[7])!, rf = Double(a[8])!, W = Int(a[9])!, H = Int(a[10])!
let sp = CGColorSpace(name: CGColorSpace.sRGB)!
func sstep(_ a: Double, _ b: Double, _ x: Double) -> Double { let t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t) }
var src = [UInt8](repeating: 0, count: W*H*4)
let c0 = CGContext(data: &src, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: sp, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c0.interpolationQuality = .high
c0.draw(im.cropping(to: CGRect(x: x, y: y, width: w, height: h))!, in: CGRect(x: 0, y: 0, width: W, height: H))
var mask = [UInt8](repeating: 0, count: W*H)
let cm = CGContext(data: &mask, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
let r = rf * Double(W)
cm.setFillColor(gray: 1, alpha: 1); cm.addPath(CGPath(roundedRect: CGRect(x: 1, y: 1, width: W-2, height: H-2), cornerWidth: r, cornerHeight: r, transform: nil)); cm.fillPath()
var hi = [UInt8](repeating: 0, count: W*H*4), lo = [UInt8](repeating: 0, count: W*H*4)
for q in 0..<(W*H) {
  let lum = (0.299 * Double(src[q*4]) + 0.587 * Double(src[q*4+1]) + 0.114 * Double(src[q*4+2])) / 255
  let m = Double(mask[q]) / 255
  let ah = sstep(0.5, 1.0, lum) * 0.85 * m
  let al = (1 - sstep(0.04, 0.5, lum)) * 0.6 * m
  let vh = UInt8(ah * 255); hi[q*4] = vh; hi[q*4+1] = vh; hi[q*4+2] = vh; hi[q*4+3] = vh
  lo[q*4+3] = UInt8(al * 255)
}
func save(_ b: inout [UInt8], _ path: String) {
  let c = CGContext(data: &b, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: sp, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(d, c.makeImage()!, nil); CGImageDestinationFinalize(d) }
save(&hi, a[2]); save(&lo, a[3])
if a.count > 14 {
  let R = Double(a[12])!, G = Double(a[13])!, B = Double(a[14])!
  var pv = [UInt8](repeating: 0, count: W*H*4)
  for q in 0..<(W*H) { let m = Double(mask[q]) / 255, al = Double(lo[q*4+3]) / 255, ah = Double(hi[q*4+3]) / 255
    func mix(_ c: Double) -> UInt8 { let v = (c * (1 - al)) * (1 - ah) + 255 * ah; return UInt8(min(255, 30 * (1 - m) + v * m)) }
    pv[q*4] = mix(R); pv[q*4+1] = mix(G); pv[q*4+2] = mix(B); pv[q*4+3] = 255 }
  save(&pv, a[11]) }
