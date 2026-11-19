// mean img u0 v0 u1 v1 [mapX mapY mapW mapH] : mean sRGB of a normalized box; optional map from frame coords into the image's pixel box
import Foundation; import CoreGraphics; import ImageIO
let a = CommandLine.arguments
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!; let im = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let w = im.width, h = im.height; var buf = [UInt8](repeating: 0, count: w*h*4)
let c = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.draw(im, in: CGRect(x: 0, y: 0, width: w, height: h))
var u0 = Double(a[2])!, v0 = Double(a[3])!, u1 = Double(a[4])!, v1 = Double(a[5])!
var ox = 0.0, oy = 0.0, sw = Double(w), sh = Double(h)
if a.count > 9 { let k = Double(w)/3168.0; ox = Double(a[6])!*k; oy = Double(a[7])!*k; sw = Double(a[8])!*k; sh = Double(a[9])!*k }
let x0 = Int(ox + u0*sw), x1 = Int(ox + u1*sw), y0 = Int(oy + v0*sh), y1 = Int(oy + v1*sh)
var r = 0.0, g = 0.0, b = 0.0, n = 0.0
for y in y0..<y1 { for x in x0..<x1 { let k = (y*w+x)*4; r += Double(buf[k]); g += Double(buf[k+1]); b += Double(buf[k+2]); n += 1 } }
print(String(format: "%.0f %.0f %.0f", r/n, g/n, b/n))
