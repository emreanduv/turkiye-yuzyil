import SwiftUI

/// Bayrak oranlarına yakın hilal (iç daire %80, sağa %20 kaydırılmış; çift-tek dolgu).
struct Hilal: Shape {
    func path(in r: CGRect) -> Path {
        let R = min(r.width, r.height) / 2
        let c = CGPoint(x: r.midX, y: r.midY)
        var p = Path()
        p.addEllipse(in: CGRect(x: c.x - R, y: c.y - R, width: 2 * R, height: 2 * R))
        let ri = R * 0.8, cx = c.x + R * 0.2
        p.addEllipse(in: CGRect(x: cx - ri, y: c.y - ri, width: 2 * ri, height: 2 * ri))
        return p
    }
}

/// Beş köşeli yıldız.
struct Yildiz: Shape {
    var donus: Double = -18
    func path(in r: CGRect) -> Path {
        let R = min(r.width, r.height) / 2, ic = R * 0.382
        let c = CGPoint(x: r.midX, y: r.midY)
        var p = Path()
        for i in 0..<10 {
            let a = (donus + Double(i) * 36) * .pi / 180
            let rr = i % 2 == 0 ? R : ic
            let pt = CGPoint(x: c.x + rr * CGFloat(Foundation.cos(a)), y: c.y + rr * CGFloat(Foundation.sin(a)))
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }
}

/// Hilal + yıldız rozeti.
struct HilalYildiz: View {
    var renk: Color = Anduv1923.al()
    var body: some View {
        GeometryReader { g in
            let s = min(g.size.width, g.size.height)
            ZStack {
                Hilal().fill(renk, style: FillStyle(eoFill: true))
                    .frame(width: s, height: s)
                Yildiz().fill(.white)
                    .frame(width: s * 0.25, height: s * 0.25)
                    .offset(x: s * 0.31)
            }
            .frame(width: g.size.width, height: g.size.height)
        }
    }
}

/// Cumhuriyet Bayramı'na (29 Ekim) kalan gün; bugün 29 Ekim ise 0.
enum Takvim1923 {
    static func bayramaKalanGun(_ simdi: Date = .now, _ cal: Calendar = .current) -> Int {
        let bugun = cal.startOfDay(for: simdi)
        let yil = cal.component(.year, from: bugun)
        var hedef = cal.date(from: DateComponents(year: yil, month: 10, day: 29))!
        if hedef < bugun { hedef = cal.date(from: DateComponents(year: yil + 1, month: 10, day: 29))! }
        return cal.dateComponents([.day], from: bugun, to: hedef).day ?? 0
    }
    static func cumhuriyetYasi(_ simdi: Date = .now, _ cal: Calendar = .current) -> Int {
        let y = cal.component(.year, from: simdi)
        let gecti = bayramaKalanGun(simdi, cal) == 0 || cal.component(.month, from: simdi) > 10
            || (cal.component(.month, from: simdi) == 10 && cal.component(.day, from: simdi) >= 29)
        return y - 1923 - (gecti ? 0 : 1)
    }
    /// Yılın geçen oranı (0...1) — köşe göstergesi için.
    static func yilOrani(_ simdi: Date = .now, _ cal: Calendar = .current) -> Double {
        guard let aralik = cal.dateInterval(of: .year, for: simdi) else { return 0 }
        return simdi.timeIntervalSince(aralik.start) / aralik.duration
    }
}

/// Uygulamanın dilleri; ilk açılışta sorulur.
enum Dil: String, CaseIterable, Identifiable {
    case tr, en, az, kk, uz, de
    var id: String { rawValue }
    var ad: String {
        switch self {
        case .tr: return "Türkçe"; case .en: return "English"; case .az: return "Azərbaycanca"
        case .kk: return "Қазақша"; case .uz: return "Oʻzbekcha"; case .de: return "Deutsch"
        }
    }
    func metin(_ k: Anahtar) -> String {
        let t: [Anahtar: [Dil: String]] = [
            .gun: [.tr: "gün", .en: "days", .az: "gün", .kk: "күн", .uz: "kun", .de: "Tage"],
            .bayram: [.tr: "29 Ekim'e", .en: "to 29 Oct", .az: "29 Oktyabra", .kk: "29 қазанға", .uz: "29-oktabrga", .de: "bis 29. Okt."],
            .dilSec: [.tr: "Dil seçin", .en: "Choose language", .az: "Dil seçin", .kk: "Тілді таңдаңыз", .uz: "Tilni tanlang", .de: "Sprache wählen"],
        ]
        return t[k]?[self] ?? t[k]?[.en] ?? ""
    }
    enum Anahtar { case gun, bayram, dilSec }
}
