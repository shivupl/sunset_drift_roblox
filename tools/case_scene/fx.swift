// fx kind out W H : the case opening's effect textures, white with alpha (vignette: black).
//   rays     a burst of soft rays from the middle, fading to the rim
//   ring     a thin soft ring near the rim (the shock ring on the bench)
//   pillar   a column of light: bright and narrow at the foot, wide and gone at the top
//   star     a four-point glint
//   puff     a lumpy soft cloud (dust, smoke)
//   vignette black, clear in the middle, darkening to the corners
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments; let kind = a[1]; let W = Int(a[3])!, H = Int(a[4])!
var seed: UInt64 = 20261119
func rnd() -> Double { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return Double((seed >> 33) & 0xFFFFFF) / Double(0xFFFFFF) }
func sstep(_ a: Double, _ b: Double, _ x: Double) -> Double { let t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t) }
var rays: [(Double, Double, Double)] = []
for _ in 0..<26 { rays.append((rnd() * 2 * .pi, 0.25 + 0.75 * rnd(), 60 + 500 * rnd())) }
var lumps: [(Double, Double, Double, Double)] = []
for _ in 0..<14 { lumps.append((rnd() * 1.0 - 0.5, rnd() * 1.0 - 0.5, 0.18 + 0.22 * rnd(), 0.5 + 0.5 * rnd())) }
var buf = [UInt8](repeating: 0, count: W*H*4)
for j in 0..<H { for i in 0..<W {
  let x = (Double(i)+0.5)/Double(W)*2-1, y = (Double(j)+0.5)/Double(H)*2-1
  let r = sqrt(x*x + y*y); var al = 0.0; var white = true
  switch kind {
  case "rays":
    let th = atan2(y, x); var f = 0.0
    for (t0, amp, sharp) in rays { var d = abs(th - t0); if d > .pi { d = 2 * .pi - d }; f += amp * exp(-d * d * sharp) }
    f = min(1, f * 0.9 + 0.06)
    al = f * pow(max(0, 1 - r), 1.35) * sstep(0.0, 0.12, r) + 0.5 * exp(-r * r * 30)
  case "ring":
    al = exp(-pow((r - 0.82) / 0.05, 2)) + 0.25 * exp(-pow((r - 0.74) / 0.14, 2)) * sstep(0.3, 0.8, r)
    al *= 1 - sstep(0.93, 1.0, r)
  case "pillar":
    let v = 1 - (Double(j)+0.5)/Double(H) // 0 at the foot (bottom of the image), 1 at the top
    let wide = 0.16 + 0.6 * v
    al = exp(-pow(x / wide, 2) * 2.2) * pow(1 - v, 1.6) * sstep(0.0, 0.06, v)
    al *= 1 - sstep(0.8, 1.0, abs(x))
  case "star":
    let core = exp(-r * r * 70)
    let hx = exp(-abs(y) * 60) * exp(-abs(x) * 3.2), vy = exp(-abs(x) * 60) * exp(-abs(y) * 3.2)
    al = min(1, core + 0.85 * (hx + vy)) * (1 - sstep(0.85, 1.0, max(abs(x), abs(y))))
  case "puff":
    var f = 0.0
    for (lx, ly, lr, la) in lumps { let dx = x - lx, dy = y - ly; f += la * exp(-(dx*dx + dy*dy) / (lr * lr)) }
    al = min(1, f * 0.55) * (1 - sstep(0.7, 1.0, r))
  case "vignette":
    white = false
    let d = sqrt(x*x*0.85 + y*y*1.1)
    al = sstep(0.5, 1.3, d) * 0.9
  default: break }
  al = min(1, max(0, al)); let v = UInt8(al * 255); let q = (j*W+i)*4
  let c: UInt8 = white ? v : 0 // premultiplied
  buf[q] = c; buf[q+1] = c; buf[q+2] = c; buf[q+3] = v }}
let ctx = CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
