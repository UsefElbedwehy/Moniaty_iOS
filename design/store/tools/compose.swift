// Composes App Store screenshot sets in the Munyati panorama style (burgundy, gold + ivory wave,
// phone frames, headline + subline), then cuts the panorama into frames.
//
//   swift compose.swift <shotsDir> <outDir> <width> <height> <lang> <logo.png>
//
// <shotsDir> holds raw captures named store-<lang>-<name>.png (from StoreScreenshotsTests).
import AppKit

let args = CommandLine.arguments
guard args.count == 7 else { print("usage: compose.swift shotsDir outDir width height lang logo"); exit(1) }
let shotsDir = args[1], outDir = args[2], lang = args[5], logoPath = args[6]
let W = CGFloat(Double(args[3])!), H = CGFloat(Double(args[4])!)
let isAr = lang == "ar"

func hex(_ v: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
            blue: CGFloat(v & 0xFF) / 255, alpha: a)
}
let deep = hex(0x6E0A2E), burgundy = hex(0x8A0D3A), gold = hex(0xDFC389), ivory = hex(0xF2E5D2)

struct Frame { let shot: String; let head: (String, String); let sub: (String, String) }
let frames: [Frame] = [
    Frame(shot: "01-home", head: ("منيتي", "Munyati"),
          sub: ("كل تجهيزات العروس في مكان واحد", "Everything for the bride, in one place")),
    Frame(shot: "05-explore", head: ("مقدّمات خدمة موثّقات", "Verified providers"),
          sub: ("في الدمام والخبر والقطيف", "In Dammam, Khobar and Qatif")),
    Frame(shot: "02-service", head: ("احجزي موعدك بسهولة", "Book in a few taps"),
          sub: ("اختاري اليوم والوقت المناسبين", "Pick the day and time that suit you")),
    Frame(shot: "06-bookings", head: ("كل حجوزاتك في مكان واحد", "All your bookings together"),
          sub: ("ادفعي لمقدّمة الخدمة وارفعي الإيصال", "Pay the provider and upload the receipt")),
    Frame(shot: "10-booking-detail", head: ("تابعي كل خطوة", "Follow every step"),
          sub: ("إشعار مع كل تحديث في حجزك", "A notification at every update")),
    Frame(shot: "07-profile", head: ("زفافك ضمن ميزانيتك", "Your wedding, within budget"),
          sub: ("حدّدي الميزانية ونخصم كل حجز تلقائياً", "Each booking is deducted automatically")),
    Frame(shot: "04-provider", head: ("تقييمات حقيقية", "Real reviews"),
          sub: ("من عرائس قبلك", "From brides before you")),
    Frame(shot: "12-provider-bookings", head: ("مقدّمة خدمة؟", "A service provider?"),
          sub: ("استقبلي طلبات الحجز من العرائس", "Receive booking requests from brides")),
    Frame(shot: "08-studio", head: ("اعرضي خدماتك", "Show your services"),
          sub: ("مجاناً لمقدّمات الخدمة", "Free for service providers")),
    Frame(shot: "15-landing", head: ("ابدئي الآن", "Start now"),
          sub: ("للعروس، للمعازيم، ولمقدّمة الخدمة", "For brides, guests and providers")),
]
// In Arabic the store reads right to left, but each upload is its own image, so frame i is
// always image i; the wave simply runs continuously from image 1 to image 10.
let n = frames.count
let PW = W * CGFloat(n)

let ctx = CGContext(data: nil, width: Int(PW), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
// Flip so y grows downward.
ctx.translateBy(x: 0, y: H); ctx.scaleBy(x: 1, y: -1)
let ns = NSGraphicsContext(cgContext: ctx, flipped: true)
NSGraphicsContext.current = ns

// Background
ctx.setFillColor(deep.cgColor); ctx.fill(CGRect(x: 0, y: 0, width: PW, height: H))

// The wave: three stacked curves -> gold band, ivory band, burgundy below.
func waveY(_ x: CGFloat, _ offset: CGFloat) -> CGFloat {
    let t = x / W
    return H * (0.50 + 0.075 * sin(t * .pi * 0.9 + 0.6) + 0.025 * sin(t * .pi * 2.3)) + offset
}
func band(from a: CGFloat, to b: CGFloat?, color: NSColor) {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: 0, y: waveY(0, a)))
    var x: CGFloat = 0
    while x <= PW { path.addLine(to: CGPoint(x: x, y: waveY(x, a))); x += 4 }
    if let b {
        x = PW
        while x >= 0 { path.addLine(to: CGPoint(x: x, y: waveY(x, b))); x -= 4 }
    } else {
        path.addLine(to: CGPoint(x: PW, y: H)); path.addLine(to: CGPoint(x: 0, y: H))
    }
    path.closeSubpath()
    ctx.addPath(path); ctx.setFillColor(color.cgColor); ctx.fillPath()
}
let g = H * 0.028, iv = H * 0.05
band(from: 0, to: nil, color: burgundy)
band(from: 0, to: g, color: gold)
band(from: g, to: g + iv, color: ivory)

// Device frame with the capture inside.
func device(_ img: CGImage, _ rect: CGRect) {
    let bezel = rect.width * 0.032
    let r = rect.width * 0.11
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: H * 0.012), blur: H * 0.035,
                  color: NSColor.black.withAlphaComponent(0.45).cgColor)
    ctx.addPath(CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil))
    ctx.setFillColor(hex(0x111113).cgColor); ctx.fillPath()
    ctx.restoreGState()
    // Titanium edge
    let edge = rect.insetBy(dx: 2, dy: 2)
    ctx.addPath(CGPath(roundedRect: edge, cornerWidth: r - 2, cornerHeight: r - 2, transform: nil))
    ctx.setStrokeColor(hex(0x55555A).cgColor); ctx.setLineWidth(max(3, rect.width * 0.004)); ctx.strokePath()
    let screen = rect.insetBy(dx: bezel, dy: bezel)
    let sr = r - bezel
    ctx.saveGState()
    ctx.addPath(CGPath(roundedRect: screen, cornerWidth: sr, cornerHeight: sr, transform: nil)); ctx.clip()
    // Draw image upright in a flipped context.
    ctx.translateBy(x: screen.minX, y: screen.maxY); ctx.scaleBy(x: 1, y: -1)
    ctx.draw(img, in: CGRect(x: 0, y: 0, width: screen.width, height: screen.height))
    ctx.restoreGState()
}

func text(_ s: String, size: CGFloat, weight: NSFont.Weight, color: NSColor, centerX: CGFloat, top: CGFloat, width: CGFloat) -> CGFloat {
    let p = NSMutableParagraphStyle()
    p.alignment = .center
    p.baseWritingDirection = isAr ? .rightToLeft : .leftToRight
    p.lineHeightMultiple = 1.05
    let attr = NSAttributedString(string: s, attributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color, .paragraphStyle: p])
    let bounds = attr.boundingRect(with: CGSize(width: width, height: H), options: [.usesLineFragmentOrigin, .usesFontLeading])
    attr.draw(with: CGRect(x: centerX - width / 2, y: top, width: width, height: bounds.height + 4),
              options: [.usesLineFragmentOrigin, .usesFontLeading])
    return bounds.height
}

func load(_ path: String) -> CGImage? {
    guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else { return nil }
    return CGImageSourceCreateImageAtIndex(src, 0, nil)
}

let logo = load(logoPath)
let headSize = W * 0.062, subSize = W * 0.044, textW = W * 0.84

for (i, f) in frames.enumerated() {
    guard let img = load("\(shotsDir)/store-\(lang)-\(f.shot).png") else { print("missing \(f.shot)"); continue }
    let x0 = CGFloat(i) * W, cx = x0 + W / 2
    let aspect = CGFloat(img.height) / CGFloat(img.width)
    let devW = W * 0.70
    // Bezel adds to both sides; keep the screen at the capture's aspect.
    let devH = (devW - 2 * devW * 0.032) * aspect + 2 * devW * 0.032
    let head = isAr ? f.head.0 : f.head.1, sub = isAr ? f.sub.0 : f.sub.1
    if i == 0 {
        // Logo, brand name, tagline, then the phone running off the bottom.
        var y = H * 0.045
        if let logo {
            let s = W * 0.20
            ctx.saveGState()
            ctx.translateBy(x: cx - s / 2, y: y + s); ctx.scaleBy(x: 1, y: -1)
            ctx.draw(logo, in: CGRect(x: 0, y: 0, width: s, height: s))
            ctx.restoreGState()
            y += s + H * 0.012
        }
        y += text(head, size: W * 0.085, weight: .heavy, color: .white, centerX: cx, top: y, width: textW)
        y += H * 0.004
        y += text(sub, size: subSize, weight: .medium, color: ivory, centerX: cx, top: y, width: textW)
        device(img, CGRect(x: cx - devW / 2, y: max(y + H * 0.035, H * 0.36), width: devW, height: devH))
    } else if i % 2 == 1 {
        // Phone runs off the top, text underneath.
        let top = H * 0.70 - devH
        device(img, CGRect(x: cx - devW / 2, y: top, width: devW, height: devH))
        var y = H * 0.765
        y += text(head, size: headSize, weight: .heavy, color: .white, centerX: cx, top: y, width: textW)
        y += H * 0.008
        _ = text(sub, size: subSize, weight: .medium, color: ivory, centerX: cx, top: y, width: textW)
    } else {
        // Text on top, phone runs off the bottom.
        var y = H * 0.07
        y += text(head, size: headSize, weight: .heavy, color: .white, centerX: cx, top: y, width: textW)
        y += H * 0.008
        _ = text(sub, size: subSize, weight: .medium, color: ivory, centerX: cx, top: y, width: textW)
        device(img, CGRect(x: cx - devW / 2, y: H * 0.30, width: devW, height: devH))
    }
}

NSGraphicsContext.current = nil
let pano = ctx.makeImage()!
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
for i in 0..<n {
    let crop = pano.cropping(to: CGRect(x: CGFloat(i) * W, y: 0, width: W, height: H))!
    let rep = NSBitmapImageRep(cgImage: crop)
    let data = rep.representation(using: .png, properties: [:])!
    try! data.write(to: URL(fileURLWithPath: String(format: "%@/%@-%02d.png", outDir, lang, i + 1)))
}
let prep = NSBitmapImageRep(cgImage: pano)
try! prep.representation(using: .jpeg, properties: [.compressionFactor: 0.8])!
    .write(to: URL(fileURLWithPath: "\(outDir)/\(lang)-panorama-preview.jpg"))
print("wrote \(n) frames to \(outDir)")
