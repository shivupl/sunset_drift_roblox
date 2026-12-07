// Draws the left column's other icons (src/client/TopBar.luau, TILE_ICONS):
// four more pairs of a STORE and a GARAGE icon for the tiles, the owner's ask
// of 2026-12-06 ("same for the left side menu options, make more variations.
// change the icons also etc"). White on transparent for the game to tint,
// 128 px cells, filled as the bag and the car are (row_icons.swift), in this
// order:
//   0 a price tag      1 a wrench
//   2 a cart           3 a garage door under its roof
//   4 a shop's awning  5 a steering wheel
//   6 a coin stack     7 a car from the front
//
//   swift tools/concepts/tile_icons.swift out.png [preview.png]
//
// The drawings are on a 24-unit grid, 76 px in a 128 px cell, as the other
// sheets' are (TopBar's ICON_CROP shows them the same size), each centred in
// its cell. The optional preview is the sheet over the game's dark block.
import AppKit

let a = CommandLine.arguments
guard a.count >= 2 else { fatalError("usage: out.png [preview.png]") }
let cell = 128.0, icon = 76.0, n = 8
let w = cell * Double(n), h = cell

func sheet(dark: Bool) -> CGImage {
    let ctx = CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    if dark {
        ctx.setFillColor(CGColor(red: 0.125, green: 0.094, blue: 0.169, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    }
    let white = CGColor(red: 1, green: 1, blue: 1, alpha: 1)
    ctx.setFillColor(white)
    ctx.setStrokeColor(white)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    func inCell(_ i: Int, _ draw: () -> Void) {
        ctx.saveGState()
        let k = icon / 24.0
        ctx.translateBy(x: Double(i) * cell + (cell - icon) / 2, y: h - (cell - icon) / 2)
        ctx.scaleBy(x: k, y: -k)
        draw()
        ctx.restoreGState()
    }
    // On the dark preview a cut shows the dark again.
    func cut(_ path: CGPath) {
        ctx.saveGState()
        if dark {
            ctx.setFillColor(CGColor(red: 0.125, green: 0.094, blue: 0.169, alpha: 1))
        } else {
            ctx.setBlendMode(.clear)
        }
        ctx.addPath(path)
        ctx.fillPath()
        ctx.restoreGState()
    }
    func fill(_ path: CGPath) {
        ctx.addPath(path)
        ctx.fillPath()
    }
    func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double = 0) -> CGPath {
        CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: r, cornerHeight: r, transform: nil)
    }
    func disc(_ x: Double, _ y: Double, _ r: Double) -> CGPath {
        CGPath(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r), transform: nil)
    }
    func poly(_ pts: [(Double, Double)]) -> CGPath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: pts[0].0, y: pts[0].1))
        for q in pts.dropFirst() { p.addLine(to: CGPoint(x: q.0, y: q.1)) }
        p.closeSubpath()
        return p
    }

    // 0. A price tag leaning a quarter turn back, its hole near the point.
    inCell(0) {
        ctx.translateBy(x: 12, y: 12)
        ctx.rotate(by: -.pi / 4)
        ctx.translateBy(x: -12, y: -12)
        let tag = CGMutablePath()
        tag.move(to: CGPoint(x: 2.2, y: 12))
        tag.addLine(to: CGPoint(x: 7.6, y: 6.2))
        tag.addLine(to: CGPoint(x: 20.2, y: 6.2))
        tag.addQuadCurve(to: CGPoint(x: 21.8, y: 7.8), control: CGPoint(x: 21.8, y: 6.2))
        tag.addLine(to: CGPoint(x: 21.8, y: 16.2))
        tag.addQuadCurve(to: CGPoint(x: 20.2, y: 17.8), control: CGPoint(x: 21.8, y: 17.8))
        tag.addLine(to: CGPoint(x: 7.6, y: 17.8))
        tag.closeSubpath()
        fill(tag)
        cut(disc(8.2, 12, 1.7))
    }

    // 1. A wrench across the cell, its open jaw up and right.
    inCell(1) {
        ctx.setLineWidth(3.4)
        ctx.move(to: CGPoint(x: 5.0, y: 19.0))
        ctx.addLine(to: CGPoint(x: 14.2, y: 9.8))
        ctx.strokePath()
        fill(disc(16.6, 7.4, 5.0))
        ctx.saveGState()
        ctx.translateBy(x: 16.6, y: 7.4)
        ctx.rotate(by: .pi / 4)
        cut(rect(-1.6, -6.2, 3.2, 6.4, 0.6))
        ctx.restoreGState()
        cut(disc(5.0, 19.0, 0.9))
    }

    // 2. A cart: the basket, its handle, two wheels.
    inCell(2) {
        ctx.setLineWidth(2.0)
        ctx.move(to: CGPoint(x: 1.6, y: 4.0))
        ctx.addLine(to: CGPoint(x: 4.6, y: 4.0))
        ctx.addLine(to: CGPoint(x: 7.6, y: 15.6))
        ctx.addLine(to: CGPoint(x: 19.0, y: 15.6))
        ctx.strokePath()
        fill(poly([(5.4, 6.8), (22.2, 6.8), (20.2, 14.0), (7.2, 14.0)]))
        fill(disc(9.2, 19.6, 2.0))
        fill(disc(17.6, 19.6, 2.0))
    }

    // 3. A garage under its roof, the shutter down in three slats.
    inCell(3) {
        fill(poly([(1.6, 10.2), (12, 2.6), (22.4, 10.2), (22.4, 21.4), (1.6, 21.4)]))
        cut(rect(5.6, 11.6, 12.8, 9.8))
        for y in [12.8, 15.6, 18.4] {
            fill(rect(6.8, y, 10.4, 1.8, 0.4))
        }
    }

    // 4. A shop: a scalloped awning over the front, a door in it.
    inCell(4) {
        fill(rect(2.4, 3.0, 19.2, 5.2, 1.0))
        for i in 0..<4 {
            fill(disc(4.8 + Double(i) * 4.8, 8.0, 2.4))
        }
        fill(rect(4.0, 11.8, 16.0, 9.6, 1.0))
        cut(rect(9.8, 14.4, 4.4, 7.4, 0.6))
    }

    // 5. A steering wheel: the rim, three spokes, the hub.
    inCell(5) {
        fill(disc(12, 12, 10.0))
        cut(disc(12, 12, 7.6))
        fill(rect(3.0, 10.9, 18.0, 2.4))
        fill(rect(10.8, 12.0, 2.4, 9.0))
        fill(disc(12, 12.2, 3.0))
        cut(disc(12, 12.2, 1.1))
    }

    // 6. Coins: a stack of four and one stood up beside it.
    inCell(6) {
        for (i, y) in [17.6, 13.8, 10.0, 6.2].enumerated() {
            let x = 1.8 + (i % 2 == 0 ? 0 : 0.8)
            fill(rect(x, y, 12.6, 3.4, 1.7))
        }
        fill(disc(17.4, 15.0, 5.6))
        cut(disc(17.4, 15.0, 4.0))
        fill(disc(17.4, 15.0, 2.8))
    }

    // 7. A car from the front: roof and glass, lamps, grille, two tyres.
    inCell(7) {
        fill(poly([(5.4, 11.0), (7.6, 4.6), (16.4, 4.6), (18.6, 11.0)]))
        cut(poly([(7.6, 10.0), (9.0, 6.2), (15.0, 6.2), (16.4, 10.0)]))
        fill(rect(1.8, 10.4, 20.4, 8.6, 2.4))
        cut(disc(6.0, 14.4, 1.7))
        cut(disc(18.0, 14.4, 1.7))
        cut(rect(9.4, 13.4, 5.2, 2.0, 0.6))
        fill(rect(3.2, 18.0, 4.2, 3.6, 1.0))
        fill(rect(16.6, 18.0, 4.2, 3.6, 1.0))
    }
    return ctx.makeImage()!
}

func write(_ image: CGImage, _ path: String) {
    let rep = NSBitmapImageRep(cgImage: image)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

write(sheet(dark: false), a[1])
if a.count >= 3 {
    write(sheet(dark: true), a[2])
}
