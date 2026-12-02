import AppKit
import ScreenSaver

/// Gece Ufku ekran koruyucusu: akan ışık çizgileri, nefes alan hilal parıltısı, saat ve 1923.
@objc(GeceUfkuView)
final class GeceUfkuView: ScreenSaverView {
    private struct Cizgi { var x: CGFloat; var y: CGFloat; var boy: CGFloat; var hiz: CGFloat; var opak: CGFloat }
    private var cizgiler: [Cizgi] = []
    private var faz: CGFloat = 0
    private lazy var arkaplan: NSImage? = Bundle(for: GeceUfkuView.self).image(forResource: "gece-ufku")

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        animationTimeInterval = 1.0 / 30.0
        cizgiler = (0..<60).map { _ in yeniCizgi(rastgeleY: true) }
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }

    private func yeniCizgi(rastgeleY: Bool) -> Cizgi {
        let b = bounds
        return Cizgi(x: .random(in: -b.width * 0.3...b.width), y: rastgeleY ? .random(in: -b.height...b.height) : -b.height * 0.6,
                     boy: .random(in: b.height * 0.15...b.height * 0.55), hiz: .random(in: 1.5...5.0), opak: .random(in: 0.04...0.16))
    }

    override func animateOneFrame() {
        faz += 0.02
        for i in cizgiler.indices {
            cizgiler[i].y += cizgiler[i].hiz
            cizgiler[i].x += cizgiler[i].hiz * 0.55
            if cizgiler[i].y > bounds.height { cizgiler[i] = yeniCizgi(rastgeleY: false) }
        }
        setNeedsDisplay(bounds)
    }

    override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let b = bounds
        if let img = arkaplan { img.draw(in: b) } else { NSColor(Anduv1923.zemin()).setFill(); b.fill() }
        // akan ışık çizgileri (sağ üste doğru)
        ctx.setLineCap(.round)
        ctx.setLineWidth(max(1, b.width / 1200))
        for c in cizgiler {
            ctx.setStrokeColor(NSColor.white.withAlphaComponent(c.opak).cgColor)
            ctx.move(to: CGPoint(x: c.x, y: c.y))
            ctx.addLine(to: CGPoint(x: c.x + c.boy * 0.55, y: c.y + c.boy))
            ctx.strokePath()
        }
        // hilalin etrafında nefes alan parıltı (duvar kağıdındaki konum: x %70, y %43.5)
        let merkez = CGPoint(x: b.width * 0.70, y: b.height * (1 - 0.435))
        let r = b.height * 0.176 * (2.1 + 0.15 * CGFloat(Foundation.sin(Double(faz))))
        let renkler = [NSColor(Anduv1923.al()).withAlphaComponent(0.28 + 0.12 * CGFloat(Foundation.sin(Double(faz)))).cgColor, NSColor.clear.cgColor] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: renkler, locations: [0, 1]) {
            ctx.drawRadialGradient(grad, startCenter: merkez, startRadius: 0, endCenter: merkez, endRadius: r, options: [])
        }
        // saat
        let saat = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .short)
        let boy = b.height * 0.11
        let yazi = NSAttributedString(string: saat, attributes: [
            .font: NSFont.systemFont(ofSize: boy, weight: .bold).withWidth(.condensed),
            .foregroundColor: NSColor.white,
        ])
        let s = yazi.size()
        yazi.draw(at: CGPoint(x: b.width * 0.08, y: b.height * 0.12 + s.height * 0.35))
        let imza = NSAttributedString(string: "Bir Mr. Anduv! yapımıdır.  ·  1923", attributes: [
            .font: NSFont.systemFont(ofSize: boy * 0.16, weight: .semibold),
            .foregroundColor: NSColor(Anduv1923.murekkepSoluk()),
        ])
        imza.draw(at: CGPoint(x: b.width * 0.08 + 4, y: b.height * 0.12))
    }

    override var hasConfigureSheet: Bool { false }
    override var configureSheet: NSWindow? { nil }
}

private extension NSFont {
    func withWidth(_ w: NSFont.Width) -> NSFont {
        let d = fontDescriptor.addingAttributes([.traits: [NSFontDescriptor.TraitKey.width: w.rawValue]])
        return NSFont(descriptor: d, size: pointSize) ?? self
    }
}
