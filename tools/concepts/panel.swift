// Draws the UI's slanted block large, for a panel or a card (the car menu's
// hero and its cards, concept cars_polish_G): the same parallelogram as
// Make.art.slant, the same lean for its height (60 in 256), so a panel's
// edges run parallel to every button and tab on it. The small one is 256
// tall: stretched over a panel half a phone's screen high its slanted edges
// went soft. Two white pictures for 9-slices, tinted in Roblox:
//
//   swift tools/concepts/panel.swift outDir
//
//   panel_fill.png   the shape, filled
//   panel_edge.png   its outline, a hairline
//
// Each 564 x 1000, leaning 234 px, corners 22 px, the line 5 px. Slice both
// at Rect(280, 499, 284, 501): the caps hold the whole slanted ends.
//
// A card is the same shape drawn for a block a few fingers high (the first
// plate's country cards, its reel and its chips: Make.card): at a hundred
// pixels the panel's corners are two pixels and its line half of one, where
// the picked frames (seq_B_pick) round a card by a twelfth of its height.
//
//   swift tools/concepts/panel.swift outDir card 84 12
//
//   card_fill.png, card_edge.png   corners 84 px, the line 12 px
//
// A round block is the same shape for a button, a chip or a tab a finger
// high, rounded as the picked frames round theirs, by about a sixth of its
// height (seq_B_pick's ROLL, its chips and its PICK A COUNTRY). Corners that
// large reach past the middle of a 564 wide picture, where the 9-slice
// stretches it, so it is drawn 1000 wide and sliced at its own middle:
//
//   swift tools/concepts/panel.swift outDir round 170 24 1000
//
//   round_fill.png, round_edge.png   corners 170 px, the line 24 px; slice
//   at Rect(498, 499, 502, 501) (Make.art.roundSlice)
import AppKit

let out = CommandLine.arguments[1]
let name = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : "panel"
let r = CommandLine.arguments.count > 3 ? Double(CommandLine.arguments[3])! : 22.0
let line = CommandLine.arguments.count > 4 ? Double(CommandLine.arguments[4])! : 5.0
let w = CommandLine.arguments.count > 5 ? Double(CommandLine.arguments[5])! : 564.0
let h = 1000.0, lean = 1000.0 * 60.0 / 256.0

func shape(inset i: Double) -> CGPath {
    // CoreGraphics' origin is bottom left: the top edge sits to the right.
    // The inset keeps the outline parallel to the fill's edge: along a
    // slanted side it is measured across the side, so the corners move by
    // more than `i` along x.
    let k = (lean / h) * i
    let p = [CGPoint(x: i + k, y: i), CGPoint(x: w - lean - i + k, y: i), CGPoint(x: w - i - k, y: h - i), CGPoint(x: lean + i - k, y: h - i)]
    let path = CGMutablePath()
    path.move(to: CGPoint(x: (p[0].x + p[1].x) / 2, y: i))
    for n in 1...4 { path.addArc(tangent1End: p[n % 4], tangent2End: p[(n + 1) % 4], radius: max(r - i, 2)) }
    path.closeSubpath()
    return path
}
func canvas() -> CGContext {
    CGContext(data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0,
              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func save(_ ctx: CGContext, _ name: String) {
    let url = URL(fileURLWithPath: out).appendingPathComponent(name)
    try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!.write(to: url)
    print(url.path)
}

let fill = canvas()
fill.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
fill.addPath(shape(inset: 0)); fill.fillPath()
save(fill, name + "_fill.png")

let edge = canvas()
edge.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
edge.setLineWidth(line)
edge.addPath(shape(inset: line / 2)); edge.strokePath()
save(edge, name + "_edge.png")
