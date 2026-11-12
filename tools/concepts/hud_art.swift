// Draws the SUNSET driving HUD's flat art (HudLab/SunsetArt.luau), white for
// ImageColor3 to tint, from the pieces the owner picked off the HUD concepts
// on 2026-11-12: the bare steer chevron and the see-through pedal plates
// ("i like how sleak the controls are here, not obstrucing anything") and
// the shallow arc of ticks over the speed ("this kind of positioned/shaped
// speedometer"). Drawn, not generated: they are plain shapes and must be
// exact.
//
//   swift tools/concepts/hud_art.swift assets/generated/ui/hud/final
//
// chevron.png      256 x 256   a thick < (the right one is this, turned)
// pedal_gas.png    400 x 1000  a plate with drilled holes (the holes are holes)
// pedal_brake.png  640 x 404   a plate with four slanted slots and corner rivets
// arc_main.png     1024 x 200  the arc's start bar and its ticks up to the redline
// arc_red.png      1024 x 200  the redline's ticks, on the same canvas
// gauge_main.png   512 x 512   the round dial's rim and ticks, -140 to 50 degrees
// gauge_red.png    512 x 512   its redline, 50 to 100 degrees, on the same canvas
//
// The arc: tick centres on a circle of radius ARC_R about (512, ARC_CY),
// y down, from -29 to 29 degrees off straight up. SunsetArt.arc repeats
// these numbers to place the marker and the lit part.
import AppKit

let out = CommandLine.arguments[1]
let white = CGColor(red: 1, green: 1, blue: 1, alpha: 1)

func canvas(_ w: Int, _ h: Int, _ draw: (CGContext) -> Void, _ name: String) {
	let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
	// y down, as the layout's numbers are.
	ctx.translateBy(x: 0, y: CGFloat(h))
	ctx.scaleBy(x: 1, y: -1)
	ctx.setFillColor(white)
	ctx.setStrokeColor(white)
	draw(ctx)
	try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out + "/" + name))
}

func rounded(_ r: CGRect, _ radius: CGFloat) -> CGPath {
	return CGPath(roundedRect: r, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

// The chevron: two square-ended bars meeting at the left.
canvas(256, 256, { ctx in
	ctx.setLineWidth(40)
	ctx.setLineCap(.butt)
	ctx.setLineJoin(.miter)
	ctx.move(to: CGPoint(x: 168, y: 44))
	ctx.addLine(to: CGPoint(x: 84, y: 128))
	ctx.addLine(to: CGPoint(x: 168, y: 212))
	ctx.strokePath()
}, "chevron.png")

// The gas: a tall plate, holes drilled in a 2-1-2 pattern down it.
canvas(400, 1000, { ctx in
	ctx.addPath(rounded(CGRect(x: 0, y: 0, width: 400, height: 1000), 52))
	ctx.fillPath()
	ctx.setBlendMode(.clear)
	for row in 0..<9 {
		let y = 108.0 + Double(row) * 98.0
		let xs: [Double] = row % 2 == 0 ? [124, 276] : [200]
		for x in xs {
			ctx.fillEllipse(in: CGRect(x: x - 30, y: y - 30, width: 60, height: 60))
		}
	}
}, "pedal_gas.png")

// The brake: a wide plate, four slanted slots, a rivet in each corner.
canvas(640, 404, { ctx in
	ctx.addPath(rounded(CGRect(x: 0, y: 0, width: 640, height: 404), 52))
	ctx.fillPath()
	ctx.setBlendMode(.clear)
	for i in 0..<4 {
		ctx.saveGState()
		ctx.translateBy(x: 185.0 + Double(i) * 90.0, y: 202)
		ctx.rotate(by: 0.6)
		ctx.addPath(rounded(CGRect(x: -22, y: -112, width: 44, height: 224), 22))
		ctx.fillPath()
		ctx.restoreGState()
	}
	for p in [CGPoint(x: 62, y: 62), CGPoint(x: 578, y: 62), CGPoint(x: 62, y: 342), CGPoint(x: 578, y: 342)] {
		ctx.fillEllipse(in: CGRect(x: p.x - 17, y: p.y - 17, width: 34, height: 34))
	}
}, "pedal_brake.png")

// The arc.
let ARC_R = 973.6
let ARC_CX = 512.0
let ARC_CY = 41.0 + ARC_R
let TICK_LEN = 34.0
let TICK_W = 5.0
func tick(_ ctx: CGContext, _ deg: Double) {
	let a = deg * Double.pi / 180
	ctx.saveGState()
	ctx.translateBy(x: ARC_CX + ARC_R * sin(a), y: ARC_CY - ARC_R * cos(a))
	ctx.rotate(by: a)
	ctx.fill(CGRect(x: -TICK_W / 2, y: -TICK_LEN / 2, width: TICK_W, height: TICK_LEN))
	ctx.restoreGState()
}
canvas(1024, 200, { ctx in
	// The start bar: a thick piece of the circle itself, -29 to -24.5.
	ctx.setLineWidth(13)
	ctx.setLineCap(.butt)
	let a0 = (-90.0 - 29.0) * Double.pi / 180
	let a1 = (-90.0 - 24.5) * Double.pi / 180
	ctx.addArc(center: CGPoint(x: ARC_CX, y: ARC_CY), radius: ARC_R, startAngle: a0, endAngle: a1, clockwise: false)
	ctx.strokePath()
	var d = -22.0
	while d <= 17.0 {
		tick(ctx, d)
		d += 3
	}
}, "arc_main.png")
canvas(1024, 200, { ctx in
	for d in [20.0, 23.0, 26.0, 29.0] {
		tick(ctx, d)
	}
}, "arc_red.png")

// The round dial (SunsetSpeedos "dial"; the owner's crop of 2026-11-12, a
// thin rim over small ticks with a warm end): a rim on a circle of radius
// 236 about the canvas's middle and ticks just inside it every ten degrees,
// from -140 to 100 degrees off straight up; the last fifty are the redline.
func gauge(_ ctx: CGContext, _ from: Double, _ to: Double) {
	let c = CGPoint(x: 256, y: 256)
	ctx.setLineWidth(6)
	ctx.setLineCap(.butt)
	// y is down here, so angles run clockwise as on a dial.
	ctx.addArc(center: c, radius: 236, startAngle: (from - 90) * Double.pi / 180, endAngle: (to - 90) * Double.pi / 180, clockwise: false)
	ctx.strokePath()
	var d = (from / 10).rounded(.up) * 10
	while d <= to + 0.01 {
		if d > from + 0.01 || from == -140 {
			let a = d * Double.pi / 180
			ctx.saveGState()
			ctx.translateBy(x: c.x + 208 * sin(a), y: c.y - 208 * cos(a))
			ctx.rotate(by: a)
			ctx.fill(CGRect(x: -2, y: -11, width: 4, height: 22))
			ctx.restoreGState()
		}
		d += 10
	}
}
canvas(512, 512, { ctx in gauge(ctx, -140, 50) }, "gauge_main.png")
canvas(512, 512, { ctx in gauge(ctx, 50, 100) }, "gauge_red.png")
