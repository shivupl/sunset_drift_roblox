// The showroom floor's reflection of its glass walls (GarageInterior's
// `reflection`): a band of a painted outside, from `from` to `to` of its
// height (shares, top 0), turned upside down, blurred as a polished floor
// blurs, and fading out from its top edge (the wall) to nothing.
//
//   swift tools/concepts/reflect.swift in.png out.png [from to blur]
//
// Written 2026-11-17 for dealership F (the owner: "why does it looks so so
// bad ... until its 1:1"): the concept's floor carries the glass's light.
import AppKit
import CoreImage

let a = CommandLine.arguments
let from = a.count > 3 ? Double(a[3])! : 0.3
let to = a.count > 4 ? Double(a[4])! : 0.8
let blur = a.count > 5 ? Double(a[5])! : 14
let src = CIImage(contentsOf: URL(fileURLWithPath: a[1]))!
let W = src.extent.width, H = src.extent.height
// CoreImage's y runs up: the band from `from` to `to` measured from the top.
let band = CGRect(x: 0, y: H * (1 - to), width: W, height: H * (to - from))
var img = src.cropped(to: band)
// Upside down: the wall's foot (the band's bottom) becomes the top edge.
img = img.transformed(by: CGAffineTransform(scaleX: 1, y: -1).translatedBy(x: 0, y: -(band.minY + band.maxY)))
img = img.clampedToExtent().applyingGaussianBlur(sigma: blur).cropped(to: img.extent)
let outW = 1024.0, outH = 320.0
img = img.transformed(by: CGAffineTransform(scaleX: outW / band.width, y: outH / band.height).translatedBy(x: -img.extent.minX, y: -img.extent.minY))
// Fade: solid at the top edge, clear at the foot.
let fade = CIFilter(name: "CILinearGradient", parameters: [
    "inputPoint0": CIVector(x: 0, y: outH), "inputColor0": CIColor(red: 1, green: 1, blue: 1, alpha: 1),
    "inputPoint1": CIVector(x: 0, y: 0), "inputColor1": CIColor(red: 1, green: 1, blue: 1, alpha: 0),
])!.outputImage!.cropped(to: CGRect(x: 0, y: 0, width: outW, height: outH))
let masked = CIFilter(name: "CIBlendWithAlphaMask", parameters: [
    kCIInputImageKey: img, kCIInputBackgroundImageKey: CIImage.empty(), "inputMaskImage": fade,
])!.outputImage!
let ctx = CIContext()
let cg = ctx.createCGImage(masked, from: CGRect(x: 0, y: 0, width: outW, height: outH), format: .RGBA8, colorSpace: CGColorSpaceCreateDeviceRGB())!
try! NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
print(a[2])
