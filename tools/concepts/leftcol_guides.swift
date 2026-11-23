// Draws the true-scale references of the second left-column round
// (tools/concepts/make_leftcol2_jobs.py runs it):
//
//   base.jpg         the driving screen as built with the game's own buttons
//                    off (assets/generated/ui/refs/current/emu/
//                    hud_drive_clean_1122.jpg), widened to the 21:9 the model
//                    draws by mirroring its edges, with Roblox's own controls
//                    pasted in where the owner's phone shows them.
//   guide_<key>.jpg  the same picture with one flat box per button of that
//                    layout, each exactly the size and place it would have in
//                    the game: orange STORE, violet GARAGE, white tools and
//                    EXIT.
//
// Why: the owner, 2026-11-22, of the first left-column round: "generate some
// more left column variations, be mindful of size and whatnot tho". That
// round's pictures re-framed the screen (a bigger car, smaller steering
// arrows), so a column that looked small in them would not be small in the
// game. A layout is now given in the game's own pixels and the model is asked
// to fill boxes.
//
//   swift tools/concepts/leftcol_guides.swift capture.jpg top_row.png layouts.json out_dir [topbar_icons.png row_icons.png]
//
// layouts.json: { "<key>": [ { "kind": "store" | "garage" | "tool" | "exit",
// "x", "y", "w", "h" } ] } ("disc" and "pill": a round tool and a round-ended EXIT;
// any box may carry "round": true), in the phone screen's pixels (the 733 x 391
// emulator's, notch strips included: x = the safe area's x + 59, y = the
// playfield's y + 58).
//
// The key "_base" is not a layout: its boxes are drawn on base.jpg and under
// every guide. With the two icon sheets given (art/topbar/out/topbar_icons.png
// and assets/generated/ui/toprow/final/row_icons.png) a box of kind "icon"
// ({ "sheet": "top" | "row", "cell": n }) is a finished round tool as the
// game's "sizes" look draws it, a near-black disc with its white icon, so
// that a round about STORE and GARAGE alone (make_tiles_jobs.py) leaves the
// tools out of the model's hands: it miscounted them in the round before.
import AppKit

let a = CommandLine.arguments
guard a.count >= 5 else { fatalError("usage: capture.jpg top_row.png layouts.json out_dir") }

func load(_ path: String) -> CGImage {
    guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { fatalError("cannot read \(path)") }
    return img
}

let capture = load(a[1])
// "-" for the top-row picture: Roblox's controls are not pasted in (the
// garage round: its title block stands where the phone's wider pill would).
let top: CGImage? = a[2] == "-" ? nil : load(a[2])
let layouts = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: a[3]))) as! [String: [[String: Any]]]
let outDir = a[4]
let sheets: [String: CGImage] = a.count >= 7 ? ["top": load(a[5]), "row": load(a[6])] : [:]
// TopBar's ICON_CELL and ICON_CROP: a sheet's cell and the margin round its drawing.
let ICON_CELL = 128.0, ICON_CROP = 22.0
// A round tool's icon is this share of its disc (an 18 px icon in a 36 px disc).
let ICON_SHARE = 0.5

// The capture is the whole 851 x 391 screen (733 and two 59 px notch strips).
let SCREEN_H = 391.0
let cw = Double(capture.width), ch = Double(capture.height)
let k = ch / SCREEN_H // capture pixels per screen pixel
// The model's 21:9 at 1K is 1584 x 672: pad the sides to that shape.
let pad = ((ch * 1584.0 / 672.0 - cw) / 2).rounded()
let W = cw + pad * 2, H = ch

// Roblox's controls in the owner's phone picture (owner_top_row.png, measured
// 2026-11-22): the round button's circle and the pill, 1.45 picture pixels to
// a screen pixel (the title block beside them is 58 tall there, 40 in game).
let TOP_SCALE = 1.45
let circle = (cx: 249.0, cy: 94.0, r: 31.0)
let pill = CGRect(x: 293, y: 63, width: 199, height: 62)
// Where the round button stands on the phone: 15 px in from the safe area's
// edge, centred on the game's row (y 14 to 54).
let BUTTON_LEFT = 59.0 + 15.0, ROW_MID = 34.0

func render(_ boxes: [[String: Any]]?) -> CGImage {
    let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.interpolationQuality = .high
    // y down, as the game's pixels are counted.
    ctx.translateBy(x: 0, y: H)
    ctx.scaleBy(x: 1, y: -1)
    func draw(_ img: CGImage, _ r: CGRect) {
        ctx.saveGState()
        ctx.translateBy(x: r.minX, y: r.maxY)
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(img, in: CGRect(x: 0, y: 0, width: r.width, height: r.height))
        ctx.restoreGState()
    }
    let full = CGRect(x: 0, y: 0, width: cw, height: ch)
    draw(capture, full.offsetBy(dx: pad, dy: 0))
    // The two strips beside it: the capture mirrored about each of its edges.
    for (clip, about) in [(CGRect(x: 0, y: 0, width: pad, height: H), pad),
                          (CGRect(x: pad + cw, y: 0, width: pad, height: H), pad + cw)] {
        ctx.saveGState()
        ctx.clip(to: clip)
        ctx.translateBy(x: about * 2 - pad, y: 0)
        ctx.scaleBy(x: -1, y: 1)
        draw(capture, full)
        ctx.restoreGState()
    }

    // Roblox's controls, cut out of the phone picture by their own outlines.
    let f = k / TOP_SCALE
    let ox = pad + BUTTON_LEFT * k - (circle.cx - circle.r) * f
    let oy = ROW_MID * k - circle.cy * f
    func place(_ r: CGRect) -> CGRect {
        CGRect(x: ox + r.minX * f, y: oy + r.minY * f, width: r.width * f, height: r.height * f).insetBy(dx: 0.8, dy: 0.8)
    }
    let ring = place(CGRect(x: circle.cx - circle.r, y: circle.cy - circle.r, width: circle.r * 2, height: circle.r * 2))
    let lozenge = place(pill)
    if let top = top {
        ctx.saveGState()
        ctx.addEllipse(in: ring)
        ctx.addPath(CGPath(roundedRect: lozenge, cornerWidth: lozenge.height / 2, cornerHeight: lozenge.height / 2, transform: nil))
        ctx.clip()
        draw(top, CGRect(x: ox, y: oy, width: Double(top.width) * f, height: Double(top.height) * f))
        ctx.restoreGState()
    }

    // The layout's boxes, flat, in the colours the prompt names.
    let fills: [String: CGColor] = [
        "store": CGColor(red: 1.0, green: 0.48, blue: 0.10, alpha: 1),
        "garage": CGColor(red: 0.55, green: 0.30, blue: 0.95, alpha: 1),
        "tool": CGColor(red: 1, green: 1, blue: 1, alpha: 1),
        "exit": CGColor(red: 1, green: 1, blue: 1, alpha: 1),
        "disc": CGColor(red: 1, green: 1, blue: 1, alpha: 1),
        "pill": CGColor(red: 1, green: 1, blue: 1, alpha: 1),
        // The garage round's (make_garage8_jobs.py): a category, an item, a
        // sub-tab, the action, the picked item's name and price, an arrow.
        "cat": CGColor(red: 0.55, green: 0.30, blue: 0.95, alpha: 1),
        "item": CGColor(red: 0.05, green: 0.78, blue: 0.72, alpha: 1),
        "sub": CGColor(red: 1.0, green: 0.86, blue: 0.10, alpha: 1),
        "action": CGColor(red: 1.0, green: 0.48, blue: 0.10, alpha: 1),
        "info": CGColor(red: 1, green: 1, blue: 1, alpha: 1),
        "nav": CGColor(red: 0.20, green: 0.55, blue: 1.0, alpha: 1),
    ]
    for b in (layouts["_base"] ?? []) + (boxes ?? []) {
        let n = { (key: String) in (b[key] as! NSNumber).doubleValue }
        let r = CGRect(x: pad + n("x") * k, y: n("y") * k, width: n("w") * k, height: n("h") * k)
        let kind = b["kind"] as! String
        if kind == "icon" {
            // TopBar's DISC_COLOR at its 0.08 transparency, and the icon white.
            ctx.setFillColor(CGColor(red: 18 / 255, green: 18 / 255, blue: 21 / 255, alpha: 0.92))
            ctx.fillEllipse(in: r)
            let sheet = sheets[b["sheet"] as! String]!
            let side = ICON_CELL - 2 * ICON_CROP
            let cell = sheet.cropping(to: CGRect(x: n("cell") * ICON_CELL + ICON_CROP, y: ICON_CROP, width: side, height: side))!
            let size = r.width * ICON_SHARE
            draw(cell, CGRect(x: r.midX - size / 2, y: r.midY - size / 2, width: size, height: size))
            continue
        }
        // A round tool and its pill are drawn round: as boxes they were miscounted.
        let corner = (kind == "disc" || kind == "pill" || (b["round"] as? Bool) == true) ? r.height / 2 : 3
        ctx.setFillColor(fills[kind]!)
        ctx.addPath(CGPath(roundedRect: r, cornerWidth: corner, cornerHeight: corner, transform: nil))
        ctx.fillPath()
    }
    return ctx.makeImage()!
}

func write(_ image: CGImage, _ name: String) {
    let rep = NSBitmapImageRep(cgImage: image)
    let data = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.92])!
    try! data.write(to: URL(fileURLWithPath: outDir + "/" + name))
}

write(render(nil), "base.jpg")
for (key, boxes) in layouts where key != "_base" {
    write(render(boxes), "guide_\(key).jpg")
}
print("wrote base.jpg and \(layouts.filter { $0.key != "_base" }.count) guides, \(Int(W)) x \(Int(H)), \(String(format: "%.3f", k)) px per screen px, pad \(Int(pad))")
