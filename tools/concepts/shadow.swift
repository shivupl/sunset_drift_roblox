// Draws a cut-out car's shadow on the ground from its own outline, for a
// car that is a separate image over a painted road (the welcome's starters:
// a soft ellipse under each read as a car pasted on the picture; the owner,
// 2026-11-12: "make sure they actually kind of look like they're on the
// road a bit more").
//
//   swift tools/concepts/shadow.swift car.png shadow.png
//
// Two shadows in one picture, both black with soft edges:
//   thrown   the outline laid flat on the road away from a low sun behind
//            the car's tail (the scene's sun is at the far left and the cars
//            face the near right): each point lands `reach` of its height to
//            the right and `fall` of its height down the screen;
//   contact  the outline itself, dropped a little down and to the right
//            behind the car, darker: it shows as a dark rim under every
//            lower edge (each tyre, the sills, the bumper) and fills the gap
//            under the body between the wheels. A car seen from its corner
//            does not stand on one level line, the rear wheel is higher in
//            the picture than the front one, so a flat band under the
//            picture's foot left the rear wheel in the air (the first try).
// The picture's box, in the car picture's own width W and height H, is from
// x = -pad*W to W + reach*H + pad*W and from y = top*H to (1 + fall + pad)*H;
// the constants are printed so the layout can place it. Output is scaled to
// at most 1024 wide (an upload is shrunk to that anyway).
import AppKit
import CoreImage

let a = CommandLine.arguments
guard a.count >= 3, let car = NSImage(contentsOfFile: a[1])?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    fatalError("usage: car.png shadow.png")
}
let W = Double(car.width), H = Double(car.height)
let reach = 0.85, fall = 0.2, pad = 0.06, top = 0.0
let thrownAlpha = 0.55, contactAlpha = 0.85
// The contact shadow's drop: shares of the width and of the height.
let dropX = 0.003, dropY = 0.045
let boxX = -pad * W, boxY = top * H
let boxW = W + reach * H + 2 * pad * W, boxH = (1 + fall + pad - top) * H
let out = min(1.0, 1024.0 / boxW)
let cw = Int(boxW * out), ch = Int(boxH * out)

func layer(_ draw: (CGContext) -> Void, blur: Double) -> CGImage {
    let ctx = CGContext(data: nil, width: cw, height: ch, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    // Work in the car picture's pixels, y down from the box's top.
    ctx.translateBy(x: 0, y: Double(ch))
    ctx.scaleBy(x: out, y: -out)
    ctx.translateBy(x: -boxX, y: -boxY)
    draw(ctx)
    let img = ctx.makeImage()!
    let ci = CIImage(cgImage: img).clampedToExtent().applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: blur * out])
    return CIContext().createCGImage(ci, from: CGRect(x: 0, y: 0, width: cw, height: ch))!
}
// The outline, black, drawn through `t` (car pixels, y down).
func outline(_ ctx: CGContext, _ t: CGAffineTransform, _ alpha: Double) {
    ctx.saveGState()
    ctx.concatenate(t)
    // CGContext draws images y up: flip the picture inside its own box.
    ctx.translateBy(x: 0, y: H)
    ctx.scaleBy(x: 1, y: -1)
    let r = CGRect(x: 0, y: 0, width: W, height: H)
    ctx.clip(to: r, mask: car)
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: alpha))
    ctx.fill(r)
    ctx.restoreGState()
}
// clip(to:mask:) with an image that has alpha uses its alpha as the mask only
// when the image is a true mask; build one from the car's alpha.
let thrown = layer({ ctx in
    // x' = x + reach * (H - y);  y' = 0.96H + fall * (H - y)
    outline(ctx, CGAffineTransform(a: 1, b: 0, c: -reach, d: -fall, tx: reach * H, ty: (0.96 + fall) * H), thrownAlpha)
}, blur: W * 0.012)
let contact = layer({ ctx in
    outline(ctx, CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: dropX * W, ty: dropY * H), contactAlpha)
}, blur: W * 0.007)

let ctx = CGContext(data: nil, width: cw, height: ch, bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.draw(thrown, in: CGRect(x: 0, y: 0, width: cw, height: ch))
ctx.draw(contact, in: CGRect(x: 0, y: 0, width: cw, height: ch))
try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
print(String(format: "%@ %dx%d  box x %.3fW y %.3fH  w %.3fW h %.3fH  (H/W %.4f)", a[2], cw, ch, boxX / W, boxY / H, boxW / W, boxH / H, H / W))
