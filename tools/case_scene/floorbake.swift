// floorbake plate outPrefix planeY [x0 x1 z0 z1] : projects a painting made from one eye onto a floor plane,
// in the frame the eye is given in (DealerRoom: the turntable's view frame). Prints the floor
// rectangle it covers (x0 x1 z0 z1, studs) and writes 2 x 2 tiles of 1024, _<x half><z half> (pixel x -> -Z, y -> +X, as a Top-face SurfaceGui draws).
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments
let planeY = Double(a[3])!
// eye and axes (GarageConfig.dealer.room.camera), painting frame (canvas)
let eye = [15.34229, 5.35714, 26.57387]
let right = [0.96861, 0.01180, -0.24830], up = [-0.02650, 0.99808, -0.05596], back = [0.24716, 0.06078, 0.96707]
let th = tan(25.0 * .pi / 180), A = 1222.0 / 562.0
let cx = 317.0, cy = 171.0, cw = 2534.0, chh = 1075.0, CW = 3168.0, CH = 1344.0
func dot(_ p: [Double], _ q: [Double]) -> Double { p[0]*q[0] + p[1]*q[1] + p[2]*q[2] }
// the floor rectangle: canvas rays below the horizon met with the plane
var x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9
for iy in 0...40 { for ix in 0...40 {
  let X = Double(ix)/40*CW, Y = Double(iy)/40*CH
  let u = (X - cx)/cw, v = (Y - cy)/chh
  let xc = (u - 0.5)*2*th*A, yc = (0.5 - v)*2*th
  let dir = (0..<3).map { right[$0]*xc + up[$0]*yc - back[$0] }
  if dir[1] >= -0.02 { continue }
  let t = (planeY - eye[1]) / dir[1]
  if t > 62 { continue }
  let px = eye[0] + dir[0]*t, pz = eye[2] + dir[2]*t
  x0 = min(x0, px); x1 = max(x1, px); z0 = min(z0, pz); z1 = max(z1, pz)
}}
// an optional rectangle (the room's own floor) limits it
if a.count > 7 { x0 = max(x0, Double(a[4])!); x1 = min(x1, Double(a[5])!); z0 = max(z0, Double(a[6])!); z1 = min(z1, Double(a[7])!) }
print(String(format: "rect %.2f %.2f %.2f %.2f", x0, x1, z0, z1))
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let sw = im.width, sh = im.height; var src = [UInt8](repeating: 0, count: sw*sh*4)
let c = CGContext(data: &src, width: sw, height: sh, bitsPerComponent: 8, bytesPerRow: sw*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.draw(im, in: CGRect(x: 0, y: 0, width: sw, height: sh))
let k = Double(sw)/CW
let N = 2048
var out = [UInt8](repeating: 0, count: N*N*4)
for j in 0..<N { for i in 0..<N {
  // a Top-face SurfaceGui draws its x toward the part's -Z and its y toward +X
  // (measured with four coloured quarters, 2026-11-18)
  let pz = z1 - (Double(i)+0.5)/Double(N)*(z1-z0), px = x0 + (Double(j)+0.5)/Double(N)*(x1-x0)
  let d = [px - eye[0], planeY - eye[1], pz - eye[2]]
  let xc = dot(d, right), yc = dot(d, up), zc = -dot(d, back)
  if zc <= 0.1 { continue }
  let u = 0.5 + xc/(zc*th*A)/2, v = 0.5 - yc/(zc*th)/2
  var X = (cx + u*cw)*k, Y = (cy + v*chh)*k
  if X < 0 || Y < 0 || X > Double(sw-2) || Y > Double(sh-2) { X = min(max(X, 0), Double(sw-2)); Y = min(max(Y, 0), Double(sh-2)) }
  let ix = Int(X), iy = Int(Y), fx = X - Double(ix), fy = Y - Double(iy)
  for ch in 0..<4 {
    let v00 = Double(src[(iy*sw+ix)*4+ch]), v10 = Double(src[(iy*sw+ix+1)*4+ch]), v01 = Double(src[((iy+1)*sw+ix)*4+ch]), v11 = Double(src[((iy+1)*sw+ix+1)*4+ch])
    out[(j*N+i)*4+ch] = UInt8((v00*(1-fx)*(1-fy) + v10*fx*(1-fy) + v01*(1-fx)*fy + v11*fx*fy).rounded())
  }
}}
for ty in 0..<2 { for tx in 0..<2 {
  var tile = [UInt8](repeating: 0, count: 1024*1024*4)
  for j in 0..<1024 { for i in 0..<1024 { for ch in 0..<4 { tile[(j*1024+i)*4+ch] = out[((ty*1024+j)*N + tx*1024+i)*4+ch] } } }
  let ctx = CGContext(data: &tile, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 4096, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: "\(a[2])_\(ty)\(tx).png") as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(dst, ctx.makeImage()!, nil); CGImageDestinationFinalize(dst)
}}
