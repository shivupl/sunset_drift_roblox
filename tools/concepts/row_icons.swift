// Draws the top row's second icon sheet (src/client/TopBar.luau, ROW_ICONS):
// a shopping bag (STORE), a car seen from the side (GARAGE) and a cross
// (EXIT as a small disc), white on transparent for the game to tint, 128 px
// cells, in that order. They are the filled icons of the owner's three picks
// of 2026-11-22 (concepts topbar4 H, C and G), which the row's first sheet
// (art/topbar/make.py: outlines) does not have.
//
// Cells 3 and 4 are the bag and the car as the left column's tiles draw them
// (the owner's picks of the gradient tiles, the same day: gradtiles D, E and
// A): the bag with a heavier handle and the two dots where it meets the body,
// the car's wheels as rings. Five across in all.
//
//   swift tools/concepts/row_icons.swift out.png [preview.png]
//
// The drawings are on a 24-unit grid, 76 px in a 128 px cell, as the first
// sheet's are, so TopBar's ICON_CROP shows both the same size. The optional
// preview is the same sheet over the game's dark block, to look at.
import AppKit

let a = CommandLine.arguments
guard a.count >= 2 else { fatalError("usage: out.png [preview.png]") }
let cell = 128.0, icon = 76.0, n = 5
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
    // Cell `i` as a 24-unit grid with y down, as an SVG is written.
    func inCell(_ i: Int, _ draw: () -> Void) {
        ctx.saveGState()
        let k = icon / 24.0
        ctx.translateBy(x: Double(i) * cell + (cell - icon) / 2, y: h - (cell - icon) / 2)
        ctx.scaleBy(x: k, y: -k)
        draw()
        ctx.restoreGState()
    }
    // What is cut out of a filled shape (a window, a wheel arch).
    func cut(_ path: CGPath) {
        ctx.saveGState()
        ctx.setBlendMode(.clear)
        ctx.addPath(path)
        ctx.fillPath()
        ctx.restoreGState()
    }

    // The bag: a flat-topped body a little wider at its foot, and a thin
    // wide handle over it (a thick narrow one read as a padlock).
    func bag(_ i: Int, shoulder: Double, grip: Double, handleWidth: Double, handleTop: Double, dots: Bool) { inCell(i) {
        let body = CGMutablePath()
        body.move(to: CGPoint(x: shoulder, y: 8.6))
        body.addLine(to: CGPoint(x: 24 - shoulder, y: 8.6))
        body.addLine(to: CGPoint(x: 20.2, y: 20.2))
        body.addQuadCurve(to: CGPoint(x: 19.0, y: 21.6), control: CGPoint(x: 20.4, y: 21.6))
        body.addLine(to: CGPoint(x: 5.0, y: 21.6))
        body.addQuadCurve(to: CGPoint(x: 3.8, y: 20.2), control: CGPoint(x: 3.6, y: 21.6))
        body.closeSubpath()
        ctx.addPath(body)
        ctx.fillPath()
        let handle = CGMutablePath()
        handle.move(to: CGPoint(x: grip, y: 8.8))
        handle.addCurve(to: CGPoint(x: 24 - grip, y: 8.8), control1: CGPoint(x: grip, y: handleTop), control2: CGPoint(x: 24 - grip, y: handleTop))
        ctx.setLineWidth(handleWidth)
        ctx.addPath(handle)
        ctx.strokePath()
        if dots {
            for cx in [grip, 24 - grip] {
                cut(CGPath(ellipseIn: CGRect(x: cx - 0.95, y: 11.4 - 0.95, width: 1.9, height: 1.9), transform: nil))
            }
        }
    } }
    bag(0, shoulder: 5.6, grip: 8.2, handleWidth: 1.5, handleTop: 1.6, dots: false)
    // A heavier handle is a lower one, or the bag reads as a padlock; the
    // concepts' bag is squarer at the shoulder and its handle wider.
    bag(3, shoulder: 4.9, grip: 7.9, handleWidth: 1.9, handleTop: 3.3, dots: true)

    // The car, side on: a plain low sedan, two windows, two wheels.
    inCell(1) {
        let body = CGMutablePath()
        body.move(to: CGPoint(x: 0.6, y: 17.4))
        body.addLine(to: CGPoint(x: 0.6, y: 15.0))
        body.addQuadCurve(to: CGPoint(x: 2.0, y: 13.3), control: CGPoint(x: 0.6, y: 13.6))
        body.addLine(to: CGPoint(x: 6.2, y: 12.5))
        body.addLine(to: CGPoint(x: 9.0, y: 9.8))
        body.addQuadCurve(to: CGPoint(x: 10.8, y: 9.0), control: CGPoint(x: 9.8, y: 9.0))
        body.addLine(to: CGPoint(x: 15.6, y: 9.0))
        body.addQuadCurve(to: CGPoint(x: 17.6, y: 9.8), control: CGPoint(x: 16.8, y: 9.0))
        body.addLine(to: CGPoint(x: 20.2, y: 12.4))
        body.addLine(to: CGPoint(x: 22.2, y: 12.9))
        body.addQuadCurve(to: CGPoint(x: 23.4, y: 14.6), control: CGPoint(x: 23.4, y: 13.3))
        body.addLine(to: CGPoint(x: 23.4, y: 17.4))
        body.closeSubpath()
        ctx.addPath(body)
        ctx.fillPath()
        let front = CGMutablePath()
        front.move(to: CGPoint(x: 8.2, y: 12.5))
        front.addLine(to: CGPoint(x: 10.2, y: 10.5))
        front.addLine(to: CGPoint(x: 12.6, y: 10.5))
        front.addLine(to: CGPoint(x: 12.6, y: 12.5))
        front.closeSubpath()
        cut(front)
        let rear = CGMutablePath()
        rear.move(to: CGPoint(x: 13.9, y: 12.5))
        rear.addLine(to: CGPoint(x: 13.9, y: 10.5))
        rear.addLine(to: CGPoint(x: 16.0, y: 10.5))
        rear.addLine(to: CGPoint(x: 18.0, y: 12.5))
        rear.closeSubpath()
        cut(rear)
        for cx in [5.8, 18.2] {
            cut(CGPath(ellipseIn: CGRect(x: cx - 2.9, y: 17.2 - 2.9, width: 5.8, height: 5.8), transform: nil))
            ctx.addPath(CGPath(ellipseIn: CGRect(x: cx - 2.0, y: 17.2 - 2.0, width: 4.0, height: 4.0), transform: nil))
            ctx.fillPath()
        }
    }

    // The tiles' car: the same low sedan with its two windows a little
    // deeper, so they still read at 34 px, and its wheels as rings. (A cabin
    // a unit taller read as a toy beside the concepts' car.)
    inCell(4) {
        let body = CGMutablePath()
        body.move(to: CGPoint(x: 0.6, y: 17.4))
        body.addLine(to: CGPoint(x: 0.6, y: 14.8))
        body.addQuadCurve(to: CGPoint(x: 2.0, y: 13.2), control: CGPoint(x: 0.6, y: 13.5))
        body.addLine(to: CGPoint(x: 5.8, y: 12.4))
        body.addLine(to: CGPoint(x: 8.8, y: 9.6))
        body.addQuadCurve(to: CGPoint(x: 10.7, y: 8.8), control: CGPoint(x: 9.6, y: 8.8))
        body.addLine(to: CGPoint(x: 15.5, y: 8.8))
        body.addQuadCurve(to: CGPoint(x: 17.6, y: 9.6), control: CGPoint(x: 16.8, y: 8.8))
        body.addLine(to: CGPoint(x: 20.4, y: 12.3))
        body.addLine(to: CGPoint(x: 22.2, y: 12.8))
        body.addQuadCurve(to: CGPoint(x: 23.4, y: 14.5), control: CGPoint(x: 23.4, y: 13.2))
        body.addLine(to: CGPoint(x: 23.4, y: 17.4))
        body.closeSubpath()
        ctx.addPath(body)
        ctx.fillPath()
        let front = CGMutablePath()
        front.move(to: CGPoint(x: 8.0, y: 12.5))
        front.addLine(to: CGPoint(x: 10.3, y: 10.1))
        front.addLine(to: CGPoint(x: 12.5, y: 10.1))
        front.addLine(to: CGPoint(x: 12.5, y: 12.5))
        front.closeSubpath()
        cut(front)
        let rear = CGMutablePath()
        rear.move(to: CGPoint(x: 13.8, y: 12.5))
        rear.addLine(to: CGPoint(x: 13.8, y: 10.1))
        rear.addLine(to: CGPoint(x: 15.8, y: 10.1))
        rear.addLine(to: CGPoint(x: 18.2, y: 12.5))
        rear.closeSubpath()
        cut(rear)
        for cx in [5.8, 18.2] {
            cut(CGPath(ellipseIn: CGRect(x: cx - 3.0, y: 17.2 - 3.0, width: 6.0, height: 6.0), transform: nil))
            ctx.addPath(CGPath(ellipseIn: CGRect(x: cx - 2.3, y: 17.2 - 2.3, width: 4.6, height: 4.6), transform: nil))
            ctx.fillPath()
            cut(CGPath(ellipseIn: CGRect(x: cx - 1.0, y: 17.2 - 1.0, width: 2.0, height: 2.0), transform: nil))
        }
    }

    // The cross.
    inCell(2) {
        ctx.setLineWidth(2.4)
        ctx.move(to: CGPoint(x: 6.5, y: 6.5))
        ctx.addLine(to: CGPoint(x: 17.5, y: 17.5))
        ctx.move(to: CGPoint(x: 17.5, y: 6.5))
        ctx.addLine(to: CGPoint(x: 6.5, y: 17.5))
        ctx.strokePath()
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
