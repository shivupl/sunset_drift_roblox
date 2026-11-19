// patch in out x y w h dx dy feather : paint over (x,y,w,h) with the pixels at (x+dx, y+dy), feathered edges
import Foundation; import CoreGraphics; import ImageIO; import UniformTypeIdentifiers
let a = CommandLine.arguments
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let w = im.width, h = im.height; var buf = [UInt8](repeating: 0, count: w*h*4)
let c = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.draw(im, in: CGRect(x: 0, y: 0, width: w, height: h))
let x0 = Int(a[3])!, y0 = Int(a[4])!, pw = Int(a[5])!, ph = Int(a[6])!, dx = Int(a[7])!, dy = Int(a[8])!, f = Double(a[9])!
let src = buf
for y in (y0 - Int(f))..<(y0 + ph + Int(f)) { for x in (x0 - Int(f))..<(x0 + pw + Int(f)) {
  let ex = max(Double(x0 - x), Double(x - (x0 + pw - 1)), 0), ey = max(Double(y0 - y), Double(y - (y0 + ph - 1)), 0)
  let t = max(0, 1 - sqrt(ex*ex + ey*ey) / f)
  let k = (y*w + x)*4, ks = ((y+dy)*w + (x+dx))*4
  for ch in 0..<3 { buf[k+ch] = UInt8(Double(src[k+ch])*(1-t) + Double(src[ks+ch])*t) }
}}
let out = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, out.makeImage()!, nil); CGImageDestinationFinalize(dst)
