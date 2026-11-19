// layers split in.png base.png hi.png lo.png W H   |   layers lum in.png out.png W H [gamma]
//
// Turns one generated picture into layers a Roblox ImageLabel can tint.
//
// split: a neutral grey object cut out of its background (the store's wet paint swatch) becomes
//   base  white in the object's shape (its alpha); tinted with ImageColor3 it is the paint
//   hi    white where the object is brighter than its own middle grey (the wet highlights)
//   lo    black where it is darker (the shading)
// Laid base, lo, hi they turn any colour into that colour, wet. The middle grey is the median
// brightness of the object's own solid pixels, so the generated grey need not be exact.
//
// lum: a white-and-grey picture on black (an exhaust flame) becomes white whose alpha is the
// picture's brightness (raised to `gamma`, default 1), so black is clear and it tints cleanly.
//
// Both fit the picture inside W x H, centred, keeping its shape.
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments
guard a.count >= 6 else { fatalError("usage: split in base hi lo W H | lum in out W H [gamma]") }
let mode = a[1]
let sp = CGColorSpace(name: CGColorSpace.sRGB)!
func sstep(_ a: Double, _ b: Double, _ x: Double) -> Double { let t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t) }
func load(_ path: String, _ W: Int, _ H: Int) -> [UInt8] {
  let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
  var px = [UInt8](repeating: 0, count: W*H*4)
  let c = CGContext(data: &px, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: sp, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  c.interpolationQuality = .high
  let k = min(Double(W) / Double(im.width), Double(H) / Double(im.height))
  let w = Double(im.width) * k, h = Double(im.height) * k
  c.draw(im, in: CGRect(x: (Double(W) - w) / 2, y: (Double(H) - h) / 2, width: w, height: h))
  return px }
func save(_ b: inout [UInt8], _ W: Int, _ H: Int, _ path: String) {
  let c = CGContext(data: &b, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: sp, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(d, c.makeImage()!, nil); CGImageDestinationFinalize(d) }
// A pixel's own brightness, its premultiplied colour divided back out.
func lum(_ px: [UInt8], _ q: Int) -> (Double, Double) {
  let al = Double(px[q*4+3]) / 255
  if al <= 0.001 { return (0, 0) }
  let l = (0.299 * Double(px[q*4]) + 0.587 * Double(px[q*4+1]) + 0.114 * Double(px[q*4+2])) / 255 / al
  return (min(1, l), al) }

if mode == "split" {
  let W = Int(a[6])!, H = Int(a[7])!
  let src = load(a[2], W, H)
  var solid: [Double] = []
  for q in 0..<(W*H) { let (l, al) = lum(src, q); if al > 0.9 { solid.append(l) } }
  solid.sort()
  let mid = solid.isEmpty ? 0.5 : solid[solid.count / 2]
  var base = [UInt8](repeating: 0, count: W*H*4), hi = base, lo = base
  for q in 0..<(W*H) {
    let (l, al) = lum(src, q)
    let v = UInt8(al * 255); base[q*4] = v; base[q*4+1] = v; base[q*4+2] = v; base[q*4+3] = v
    let ah = sstep(mid + 0.06, min(1, mid + 0.42), l) * 0.9 * al
    let vh = UInt8(ah * 255); hi[q*4] = vh; hi[q*4+1] = vh; hi[q*4+2] = vh; hi[q*4+3] = vh
    lo[q*4+3] = UInt8((1 - sstep(mid - 0.3, mid - 0.03, l)) * 0.55 * al * 255)
  }
  save(&base, W, H, a[3]); save(&hi, W, H, a[4]); save(&lo, W, H, a[5])
  print("split \(a[2]): middle grey \(String(format: "%.2f", mid)) -> \(W)x\(H)")
} else if mode == "lum" {
  let W = Int(a[4])!, H = Int(a[5])!
  let gamma = a.count > 6 ? Double(a[6])! : 1
  let src = load(a[2], W, H)
  var out = [UInt8](repeating: 0, count: W*H*4)
  for q in 0..<(W*H) {
    let (l, al) = lum(src, q)
    let v = UInt8(pow(l * al, gamma) * 255); out[q*4] = v; out[q*4+1] = v; out[q*4+2] = v; out[q*4+3] = v
  }
  save(&out, W, H, a[3])
  print("lum \(a[2]) -> \(W)x\(H)")
} else { fatalError("split or lum") }
