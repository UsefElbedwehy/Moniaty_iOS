// App Store "Header" (3840x1646) and "Search Results" (3840x2560) images in the Munyati style:
// burgundy gradient, faint gold ring ornaments and sparkles, the calligraphic wordmark, a thin gold
// line, the tagline, and the gold + ivory wave from the screenshots. The search image adds two phones.
//
//   swift hero.swift <toolsDir> <shotsDir> <outDir> <lang>
import AppKit

let a = CommandLine.arguments
let tools = a[1], shots = a[2], outDir = a[3], lang = a[4]
let isAr = lang == "ar"

func hex(_ v: UInt32, _ al: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
            blue: CGFloat(v & 0xFF) / 255, alpha: al)
}
func load(_ p: String) -> CGImage {
    let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(src, 0, nil)!
}
let wordmark = load("\(tools)/wordmark-ivory.png")
let mark = load("\(tools)/mark-gold.png")
let tagline = isAr ? "كل تجهيزات العروس في مكان واحد" : "Everything for the bride, in one place"
let line2 = isAr ? "مكياج · تصوير · قاعات · حناء" : "Makeup · Photography · Venues · Henna"
let cities = isAr ? "في الدمام والخبر والقطيف" : "In Dammam, Khobar and Qatif"

func render(W: CGFloat, H: CGFloat, name: String, phones: Bool) {
    let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.translateBy(x: 0, y: H); ctx.scaleBy(x: 1, y: -1)   // y down
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: true)

    // Upright image draw in the flipped context.
    func draw(_ img: CGImage, _ r: CGRect, alpha: CGFloat = 1) {
        ctx.saveGState(); ctx.setAlpha(alpha)
        ctx.translateBy(x: r.minX, y: r.maxY); ctx.scaleBy(x: 1, y: -1)
        ctx.draw(img, in: CGRect(origin: .zero, size: r.size)); ctx.restoreGState()
    }

    // Background: radial burgundy, deeper at the edges.
    let grad = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
                          colors: [hex(0x9A1446), hex(0x8A0D3A), hex(0x6E0A2E), hex(0x5A0825)] as CFArray,
                          locations: [0, 0.35, 0.75, 1])!
    let textCX = phones ? (isAr ? W * 0.735 : W * 0.265) : W / 2
    ctx.drawRadialGradient(grad, startCenter: CGPoint(x: textCX, y: H * 0.42), startRadius: 0,
                           endCenter: CGPoint(x: textCX, y: H * 0.42), endRadius: max(W, H) * 0.75,
                           options: [.drawsAfterEndLocation])

    // Faint gold ring marks at the sides (like the app's home header).
    let mAspect = CGFloat(mark.width) / CGFloat(mark.height)
    let mh = H * 1.05
    draw(mark, CGRect(x: -mh * mAspect * 0.35, y: H * 0.02, width: mh * mAspect, height: mh), alpha: 0.07)
    draw(mark, CGRect(x: W - mh * mAspect * 0.62, y: -H * 0.30, width: mh * mAspect, height: mh), alpha: 0.06)

    // Gold four-point sparkles.
    func sparkle(_ c: CGPoint, _ r: CGFloat, _ al: CGFloat) {
        let p = CGMutablePath(), k = r * 0.22
        p.move(to: CGPoint(x: c.x, y: c.y - r))
        p.addQuadCurve(to: CGPoint(x: c.x + r, y: c.y), control: CGPoint(x: c.x + k, y: c.y - k))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y + r), control: CGPoint(x: c.x + k, y: c.y + k))
        p.addQuadCurve(to: CGPoint(x: c.x - r, y: c.y), control: CGPoint(x: c.x - k, y: c.y + k))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y - r), control: CGPoint(x: c.x - k, y: c.y - k))
        ctx.addPath(p); ctx.setFillColor(hex(0xDFC389, al)); ctx.fillPath()
    }
    for (x, y, r, al) in [(0.08, 0.16, 0.035, 0.55), (0.13, 0.30, 0.016, 0.45), (0.90, 0.20, 0.03, 0.5),
                          (0.95, 0.40, 0.014, 0.4), (0.30, 0.10, 0.012, 0.35), (0.72, 0.08, 0.018, 0.4),
                          (0.04, 0.55, 0.012, 0.35), (0.85, 0.62, 0.02, 0.35)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
        sparkle(CGPoint(x: x * W, y: y * H), r * H, al)
    }

    // Wave at the bottom: gold band then ivory band then deep burgundy.
    func waveY(_ x: CGFloat, _ off: CGFloat) -> CGFloat {
        let t = x / W
        return H * (0.86 + 0.045 * sin(t * .pi * 2.0 + 0.4)) + off
    }
    func band(_ from: CGFloat, _ to: CGFloat?, _ color: CGColor) {
        let p = CGMutablePath(); p.move(to: CGPoint(x: 0, y: waveY(0, from)))
        var x: CGFloat = 0
        while x <= W { p.addLine(to: CGPoint(x: x, y: waveY(x, from))); x += 6 }
        if let to { x = W; while x >= 0 { p.addLine(to: CGPoint(x: x, y: waveY(x, to))); x -= 6 } }
        else { p.addLine(to: CGPoint(x: W, y: H)); p.addLine(to: CGPoint(x: 0, y: H)) }
        p.closeSubpath(); ctx.addPath(p); ctx.setFillColor(color); ctx.fillPath()
    }
    let gB = H * 0.018, iB = H * 0.032
    band(0, nil, hex(0x6E0A2E)); band(0, gB, hex(0xDFC389)); band(gB, gB + iB, hex(0xF2E5D2))

    // Phones (search image only), drawn before the text so nothing overlaps it.
    if phones {
        func phone(_ img: CGImage, _ r: CGRect, rotate: CGFloat) {
            ctx.saveGState()
            ctx.translateBy(x: r.midX, y: r.midY); ctx.rotate(by: rotate); ctx.translateBy(x: -r.midX, y: -r.midY)
            let rad = r.width * 0.14, bez = r.width * 0.03
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: H * 0.02), blur: H * 0.05, color: hex(0x000000, 0.5))
            ctx.addPath(CGPath(roundedRect: r, cornerWidth: rad, cornerHeight: rad, transform: nil))
            ctx.setFillColor(hex(0x111113)); ctx.fillPath(); ctx.restoreGState()
            ctx.addPath(CGPath(roundedRect: r.insetBy(dx: 3, dy: 3), cornerWidth: rad - 3, cornerHeight: rad - 3, transform: nil))
            ctx.setStrokeColor(hex(0x5A5A60)); ctx.setLineWidth(6); ctx.strokePath()
            let s = r.insetBy(dx: bez, dy: bez)
            ctx.addPath(CGPath(roundedRect: s, cornerWidth: rad - bez, cornerHeight: rad - bez, transform: nil)); ctx.clip()
            draw(img, s)
            ctx.restoreGState()
        }
        let front = load("\(shots)/store-\(lang)-01-home.png")
        let back = load("\(shots)/store-\(lang)-05-explore.png")
        let pw = H * 0.36, ph = pw * CGFloat(front.height) / CGFloat(front.width) + pw * 0.06
        let side: CGFloat = isAr ? 1 : -1   // phones on the left in Arabic, right in English
        let baseX = isAr ? W * 0.27 : W * 0.73
        phone(back, CGRect(x: baseX - pw / 2 + side * 0 + pw * 0.38 * (isAr ? -1 : 1), y: H * 0.10, width: pw, height: ph),
              rotate: 0.06 * (isAr ? -1 : 1))
        phone(front, CGRect(x: baseX - pw / 2 + pw * 0.38 * (isAr ? 1 : -1), y: H * 0.16, width: pw, height: ph),
              rotate: 0.0)
        _ = side
    }

    // Text block: wordmark, gold line, tagline (+ extra lines on the search image).
    func text(_ s: String, _ size: CGFloat, _ weight: NSFont.Weight, _ color: NSColor, _ top: CGFloat, _ width: CGFloat) -> CGFloat {
        let p = NSMutableParagraphStyle(); p.alignment = .center
        p.baseWritingDirection = isAr ? .rightToLeft : .leftToRight
        let at = NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight),
                                                            .foregroundColor: color, .paragraphStyle: p])
        let b = at.boundingRect(with: CGSize(width: width, height: H), options: [.usesLineFragmentOrigin, .usesFontLeading])
        at.draw(with: CGRect(x: textCX - width / 2, y: top, width: width, height: b.height + 4),
                options: [.usesLineFragmentOrigin, .usesFontLeading])
        return b.height
    }
    let ivory = NSColor(srgbRed: 0xF2 / 255.0, green: 0xE5 / 255.0, blue: 0xD2 / 255.0, alpha: 1)
    let wmH = phones ? H * 0.29 : H * 0.50
    let wmW = wmH * CGFloat(wordmark.width) / CGFloat(wordmark.height)
    var y = phones ? H * 0.15 : H * 0.07
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: H * 0.008), blur: H * 0.02, color: hex(0x000000, 0.35))
    draw(wordmark, CGRect(x: textCX - wmW / 2, y: y, width: wmW, height: wmH))
    ctx.restoreGState()
    y += wmH + H * 0.035
    let lw = H * 0.20
    ctx.addPath(CGPath(roundedRect: CGRect(x: textCX - lw / 2, y: y, width: lw, height: H * 0.007),
                       cornerWidth: H * 0.0035, cornerHeight: H * 0.0035, transform: nil))
    ctx.setFillColor(hex(0xDFC389)); ctx.fillPath()
    y += H * 0.035
    let tw = phones ? W * 0.48 : W * 0.8
    y += text(tagline, phones ? (isAr ? H * 0.046 : H * 0.040) : H * 0.07, .semibold, .white, y, tw)
    if phones {
        y += H * 0.02
        y += text(line2, H * 0.036, .medium, ivory, y, tw)
        y += H * 0.008
        _ = text(cities, H * 0.036, .medium, ivory, y, tw)
    }

    NSGraphicsContext.current = nil
    let img = ctx.makeImage()!
    // App Store wants no transparency: write an opaque PNG.
    let rep = NSBitmapImageRep(cgImage: img)
    rep.hasAlpha = false
    try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
    try! rep.representation(using: .png, properties: [:])!
        .write(to: URL(fileURLWithPath: "\(outDir)/\(name)"))
    print("wrote \(name)")
}

render(W: 3840, H: 1646, name: "\(lang)-header-3840x1646.png", phones: false)
render(W: 3840, H: 2560, name: "\(lang)-search-3840x2560.png", phones: true)
