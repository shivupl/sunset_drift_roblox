// The packs' car line's icon (Make.art.perkCar): a sedan's side, white on
// clear, 128 px, beside the other perk icons:
//   swift tools/concepts/perk_car.swift out.png
import AppKit
let n = 128
let c = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
let body = CGMutablePath()
body.move(to: CGPoint(x: 8, y: 40))
body.addLine(to: CGPoint(x: 8, y: 60))
body.addQuadCurve(to: CGPoint(x: 30, y: 71), control: CGPoint(x: 12, y: 69))
body.addQuadCurve(to: CGPoint(x: 62, y: 94), control: CGPoint(x: 44, y: 94))
body.addLine(to: CGPoint(x: 76, y: 94))
body.addQuadCurve(to: CGPoint(x: 105, y: 72), control: CGPoint(x: 90, y: 94))
body.addQuadCurve(to: CGPoint(x: 121, y: 58), control: CGPoint(x: 120, y: 70))
body.addLine(to: CGPoint(x: 121, y: 40))
body.closeSubpath()
c.addPath(body); c.fillPath()
c.setBlendMode(.clear)
func window(_ p: [(Double, Double)]) { c.beginPath(); c.move(to: CGPoint(x: p[0].0, y: p[0].1)); for q in p.dropFirst() { c.addLine(to: CGPoint(x: q.0, y: q.1)) }; c.closePath(); c.fillPath() }
window([(41, 71), (52, 84), (65, 86), (65, 71)])
window([(71, 71), (71, 86), (77, 86), (94, 71)])
for x in [35.0, 95.0] { c.fillEllipse(in: CGRect(x: x - 17, y: 22, width: 34, height: 34)) }
c.setBlendMode(.normal)
for x in [35.0, 95.0] { c.fillEllipse(in: CGRect(x: x - 12, y: 27, width: 24, height: 24)) }
try! NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
