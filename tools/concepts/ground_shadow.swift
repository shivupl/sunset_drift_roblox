// Lifts a painted car's own shadow off the floor it was painted on, as a
// layer to lay under the car on another ground (the welcome's starters over
// the painted road).
//
//   swift tools/concepts/ground_shadow.swift floor.png cut.png out_car.png out_shadow.png
//
// `floor.png` is the car painted standing on a plain, even, light grey
// floor with its shadow; `cut.png` is the same picture with its background
// removed (the car alone, same size). The shadow is whatever is darker than
// the floor outside the car: its darkness becomes the alpha of a black
// picture, so over a road it darkens the road exactly as far as the painter
// darkened the floor (the tyres' contact patches, the dark under the body,
// the long soft shadow away from the sun). Shadows drawn from the car's
// outline did not read as shadows (the owner, 2026-11-12: "some wierd ass
// shaddow under the car").
//
// Writes the car trimmed to its own box (at most 900 wide) and the shadow
// trimmed to its box (at most 1024 wide), and prints where the shadow's box
// is in the car's width and height, for the layout.
import AppKit
import CoreGraphics

let a = CommandLine.arguments
guard a.count >= 5 else { fatalError("usage: floor.png cut.png out_car.png out_shadow.png") }
func load(_ path: String) -> CGImage {
    guard let i = NSImage(contentsOfFile: path)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else { fatalError("cannot read \(path)") }
    return i
}
let floorImg = load(a[1]), cutImg = load(a[2])
let w = floorImg.width, h = floorImg.height

// RGBA bytes of `img` at w x h, top row first (premultiplied: the floor is
// solid, and the cut-out is written back the same way).
func pixels(_ img: CGImage) -> [UInt8] {
    var buf = [UInt8](repeating: 0, count: w * h * 4)
    let ctx = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.interpolationQuality = .high
    ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    return buf
}
let floorPx = pixels(floorImg), cutPx = pixels(cutImg)
func lum(_ i: Int) -> Double {
    (0.299 * Double(floorPx[i]) + 0.587 * Double(floorPx[i + 1]) + 0.114 * Double(floorPx[i + 2])) / 255
}

// The floor's own grey: the median of what is outside the car round the
// picture's rim.
var rim: [Double] = []
let band = max(4, min(w, h) / 16)
for y in stride(from: 0, to: h, by: 3) {
    for x in stride(from: 0, to: w, by: 3) where x < band || y < band || x >= w - band || y >= h - band {
        let i = (y * w + x) * 4
        if cutPx[i + 3] < 6 { rim.append(lum(i)) }
    }
}
rim.sort()
// The upper part of the sorted rim: a shadow that reaches the rim must not
// pull the floor's grey down.
let ground = rim.isEmpty ? 0.8 : rim[Int(Double(rim.count) * 0.7)]

// The shadow's alpha: how much darker than the floor, less a floor of noise
// (`quiet`), a little short of full black at its darkest (`deep`).
let quiet = 0.07, deep = 0.92
var alpha = [Double](repeating: 0, count: w * h)
// The car and a few pixels round it. The cut-out's soft edge is darker than
// the floor all the way round the car, roof included: read as shadow it drew
// a dark line round the whole car (the first try). So the shadow is read
// only clear of the car, and carried in under its edge from there: where
// the floor beside the car is clean (the roof, the glass) nothing is added.
var inside = [Bool](repeating: false, count: w * h)
for p in 0..<(w * h) { inside[p] = cutPx[p * 4 + 3] > 5 }
let clear = 4
for _ in 0..<clear {
    var next = inside
    for y in 1..<(h - 1) { for x in 1..<(w - 1) {
        let p = y * w + x
        if !inside[p] && (inside[p - 1] || inside[p + 1] || inside[p - w] || inside[p + w]) { next[p] = true }
    } }
    inside = next
}
for p in 0..<(w * h) where !inside[p] {
    let d = max(0, (ground - lum(p * 4)) / ground)
    alpha[p] = min(1, max(0, (d - quiet) / (1 - quiet))) * deep
}
// Under the car's own edge the shadow carries on a few pixels, so no light
// line shows between a tyre and its shadow.
for _ in 0..<(clear + 12) {
    var next = alpha
    for y in 1..<(h - 1) {
        for x in 1..<(w - 1) {
            let p = y * w + x
            if inside[p] && alpha[p] == 0 {
                let m = max(alpha[p - 1], alpha[p + 1], alpha[p - w], alpha[p + w])
                if m > 0 { next[p] = m * 0.98 }
            }
        }
    }
    alpha = next
}

// A shadow that runs off the picture's edge would end there in a straight
// cut: it fades out over the last of the way to the sides and the foot.
let fadeX = Double(w) * 0.09, fadeY = Double(h) * 0.05
for y in 0..<h { for x in 0..<w {
    let p = y * w + x
    if alpha[p] > 0 {
        let fx = min(1, Double(min(x, w - 1 - x)) / fadeX)
        let fy = min(1, Double(h - 1 - y) / fadeY)
        alpha[p] *= fx * fy
    }
} }

// The car's box and the shadow's.
func box(_ on: (Int) -> Bool) -> (x0: Int, y0: Int, x1: Int, y1: Int) {
    var x0 = w, y0 = h, x1 = -1, y1 = -1
    for y in 0..<h { for x in 0..<w where on(y * w + x) {
        x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y)
    } }
    return (x0, y0, x1, y1)
}
let car = box { cutPx[$0 * 4 + 3] > 20 }
var sh = box { alpha[$0] > 0.05 }
// The shadow belongs to the car: nothing above its roof line is one (a
// darker corner of the floor), and it holds the car's foot at least.
sh.y0 = max(sh.y0, car.y0)
sh.x0 = min(sh.x0, car.x0); sh.x1 = max(sh.x1, car.x1); sh.y1 = max(sh.y1, car.y1)

func write(_ px: [UInt8], _ bw: Int, _ bh: Int, maxW: Int, to path: String) -> (Int, Int) {
    var src = px
    let ctx = CGContext(data: &src, width: bw, height: bh, bitsPerComponent: 8, bytesPerRow: bw * 4,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    var img = ctx.makeImage()!
    if bw > maxW {
        let k = Double(maxW) / Double(bw)
        let nw = maxW, nh = Int(Double(bh) * k)
        let small = CGContext(data: nil, width: nw, height: nh, bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        small.interpolationQuality = .high
        small.draw(img, in: CGRect(x: 0, y: 0, width: nw, height: nh))
        img = small.makeImage()!
    }
    try! NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
    return (img.width, img.height)
}

// The car, trimmed (its bytes are premultiplied already: drawn that way).
let cw = car.x1 - car.x0 + 1, chh = car.y1 - car.y0 + 1
var carOut = [UInt8](repeating: 0, count: cw * chh * 4)
for y in 0..<chh { for x in 0..<cw {
    let s = ((y + car.y0) * w + x + car.x0) * 4, d = (y * cw + x) * 4
    carOut[d] = cutPx[s]; carOut[d + 1] = cutPx[s + 1]; carOut[d + 2] = cutPx[s + 2]; carOut[d + 3] = cutPx[s + 3]
} }
let carSize = write(carOut, cw, chh, maxW: 900, to: a[3])

// The shadow: black, its alpha the floor's darkening.
let sw = sh.x1 - sh.x0 + 1, shh = sh.y1 - sh.y0 + 1
var shOut = [UInt8](repeating: 0, count: sw * shh * 4)
for y in 0..<shh { for x in 0..<sw {
    let v = alpha[(y + sh.y0) * w + x + sh.x0]
    shOut[(y * sw + x) * 4 + 3] = UInt8(min(255, max(0, v * 255)))
} }
let shSize = write(shOut, sw, shh, maxW: 1024, to: a[4])

print(String(format: "floor grey %.3f | car %dx%d -> %dx%d | shadow %dx%d | shadow box in the car's: x %.4f y %.4f w %.4f h %.4f",
             ground, cw, chh, carSize.0, carSize.1, shSize.0, shSize.1,
             Double(sh.x0 - car.x0) / Double(cw), Double(sh.y0 - car.y0) / Double(chh), Double(sw) / Double(cw), Double(shh) / Double(chh)))
