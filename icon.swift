// アプリアイコンを描画して iconset を書き出す: swift icon.swift <出力.iconset>
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

func c(_ h: Int, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(h >> 16) / 255, green: CGFloat(h >> 8 & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: a)
}
func rr(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r)
}
/// 縦向きの矢印。up が true なら上向き。(x, y) は中心、h は全長。
func arrow(_ x: CGFloat, _ y: CGFloat, _ h: CGFloat, up: Bool) -> NSBezierPath {
    let d: CGFloat = up ? 1 : -1
    let p = NSBezierPath()
    p.move(to: NSPoint(x: x, y: y - d * h / 2))
    p.line(to: NSPoint(x: x, y: y + d * h / 2))
    p.move(to: NSPoint(x: x - 62, y: y + d * (h / 2 - 62)))
    p.line(to: NSPoint(x: x, y: y + d * h / 2))
    p.line(to: NSPoint(x: x + 62, y: y + d * (h / 2 - 62)))
    p.lineWidth = 46
    p.lineCapStyle = .round
    p.lineJoinStyle = .round
    return p
}

func draw(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let t = NSAffineTransform()
    t.scale(by: CGFloat(px) / 1024)
    t.concat()

    // 背景
    NSGradient(starting: c(0x3FA2F7), ending: c(0x1B5FCB))!.draw(in: rr(100, 100, 824, 824, 185), angle: -90)
    // マウス本体
    NSGradient(starting: c(0xFFFFFF), ending: c(0xDCE8F6))!.draw(in: rr(352, 232, 320, 560, 160), angle: -90)
    // ホイール
    c(0xF5A623).setFill()
    rr(480, 560, 64, 150, 32).fill()
    // 逆向きの矢印
    c(0xFFFFFF).setStroke()
    arrow(238, 512, 300, up: true).stroke()
    arrow(786, 512, 300, up: false).stroke()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for s in [16, 32, 128, 256, 512] {
    try draw(s).write(to: out.appendingPathComponent("icon_\(s)x\(s).png"))
    try draw(s * 2).write(to: out.appendingPathComponent("icon_\(s)x\(s)@2x.png"))
}
