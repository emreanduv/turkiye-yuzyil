import SwiftUI

/// Resmî Türk Bayrağı oranları (2893 sayılı Kanun ve Tüzüğü), R = dış çember yarıçapı = bayrak eninin 1/4'ü:
/// iç çember yarıçapı 0.8R, merkezi uçum yönüne 0.25R kaymış; yıldızın çevrel çemberi yarıçapı 0.5R,
/// bir ucu hilale bakar; iç çemberin ekseni direk tarafında kestiği noktadan (−0.55R) bu uca uzaklık 1/3 G = 4/3 R,
/// yani yıldız merkezi dış çember merkezinden 1.2833R uzakta (Türk Bayrağı Tüzüğü m.4). Toplam genişlik 2.7833R.
enum AyYildizOran {
    static let icYaricap = 0.8, icKayma = 0.25, yildizKayma = 1.28333, yildizYaricap = 0.5
    static let genislik = 2.78333, ortaKayma = 0.391667
}

/// Hilal: dış daire eksi iç daire (iç daire dışarı taşan kısmıyla birlikte çıkarılır).
struct Hilal: Shape {
    func path(in r: CGRect) -> Path {
        let R = min(r.width, r.height) / 2
        let c = CGPoint(x: r.midX, y: r.midY)
        let dis = Path(ellipseIn: CGRect(x: c.x - R, y: c.y - R, width: 2 * R, height: 2 * R))
        let ri = R * AyYildizOran.icYaricap, cx = c.x + R * AyYildizOran.icKayma
        let ic = Path(ellipseIn: CGRect(x: cx - ri, y: c.y - ri, width: 2 * ri, height: 2 * ri))
        return dis.subtracting(ic)
    }
}

/// Beş köşeli yıldız; varsayılan yönde bir ucu sola (hilale) bakar.
struct Yildiz: Shape {
    var donus: Double = 180
    func path(in r: CGRect) -> Path {
        let R = min(r.width, r.height) / 2, ic = R * 0.381966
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

/// Hilal + yıldız, resmî oranlarla ve verilen alana ortalanmış.
struct HilalYildiz: View {
    var renk: Color = Anduv1923.al()
    var yildizRengi: Color = .white
    var body: some View {
        GeometryReader { g in
            let R = min(g.size.width / AyYildizOran.genislik, g.size.height / 2)
            let ox = g.size.width / 2 - R * AyYildizOran.ortaKayma
            let oy = g.size.height / 2
            ZStack(alignment: .topLeading) {
                Hilal().fill(renk)
                    .frame(width: 2 * R, height: 2 * R)
                    .position(x: ox, y: oy)
                Yildiz().fill(yildizRengi)
                    .frame(width: R, height: R)
                    .position(x: ox + R * AyYildizOran.yildizKayma, y: oy)
            }
            .frame(width: g.size.width, height: g.size.height)
        }
    }
}

/// Cumhuriyet Bayramı'na (29 Ekim) kalan gün; bugün 29 Ekim ise 0.
enum Takvim1923 {
    /// Millî ve dinî günler her yerde Türkiye saatine göre (kullanıcı yurt dışında olsa da).
    static var tr: Calendar {
        var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Istanbul")!; return c
    }
    static func bayramaKalanGun(_ simdi: Date = .now, _ cal: Calendar = Takvim1923.tr) -> Int {
        let bugun = cal.startOfDay(for: simdi)
        let yil = cal.component(.year, from: bugun)
        var hedef = cal.date(from: DateComponents(year: yil, month: 10, day: 29))!
        if hedef < bugun { hedef = cal.date(from: DateComponents(year: yil + 1, month: 10, day: 29))! }
        return cal.dateComponents([.day], from: bugun, to: hedef).day ?? 0
    }
    static func cumhuriyetYasi(_ simdi: Date = .now, _ cal: Calendar = Takvim1923.tr) -> Int {
        let y = cal.component(.year, from: simdi)
        let gecti = bayramaKalanGun(simdi, cal) == 0 || cal.component(.month, from: simdi) > 10
            || (cal.component(.month, from: simdi) == 10 && cal.component(.day, from: simdi) >= 29)
        return y - 1923 - (gecti ? 0 : 1)
    }
    /// Yılın geçen oranı (0...1) — köşe göstergesi için.
    static func yilOrani(_ simdi: Date = .now, _ cal: Calendar = Takvim1923.tr) -> Double {
        guard let aralik = cal.dateInterval(of: .year, for: simdi) else { return 0 }
        return simdi.timeIntervalSince(aralik.start) / aralik.duration
    }
}

/// Özel günler: millî bayramlar, anma günleri ve dinî günler.
/// Hepsi Türkiye saatine göre. Dinî günler: Diyanet'in yayımladığı yıllarda Diyanet tablosu, diğer yıllarda Ümmü'l-Kurâ hesabı
/// (±1 gün fark olabilir; 2028 için örnek kontrolde Diyanet'le örtüştü).
/// Saygı kuralı: bayramda altın vurgu, anma gününde sade ve sessiz görünüm; dinî günlerde yalnız yazı ve ışık, hiçbir tasvir yok.
struct OzelGun: Equatable {
    enum Tur { case milli, anma, dini, ramazan }
    let anahtar: String, tr: String, en: String, tur: Tur
    func ad(_ dil: Dil) -> String {
        switch dil {
        case .tr: return tr
        case .en: return en
        default:
            if anahtar == "ramazan", let n = Int(tr.filter(\.isNumber)) {
                switch dil { case .az: return "Ramazan, \(n)-ci gün"; case .kk: return "Рамазан, \(n)-күн"; case .uz: return "Ramazon, \(n)-kun"; default: return "Ramadan, Tag \(n)" }
            }
            let c = dil.cevir(tr)
            return c == tr ? en : c
        }
    }
}

extension Takvim1923 {
    private static var istanbul: Calendar {
        var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Istanbul")!; return c
    }
    private static let milli: [String: OzelGun] = [
        "03-12": OzelGun(anahtar: "12-mart", tr: "İstiklal Marşı'nın Kabulü", en: "Adoption of the National Anthem", tur: .anma),
        "03-18": OzelGun(anahtar: "18-mart", tr: "Çanakkale Zaferi ve Şehitleri Anma Günü", en: "Çanakkale Victory and Martyrs' Day", tur: .anma),
        "04-23": OzelGun(anahtar: "23-nisan", tr: "Ulusal Egemenlik ve Çocuk Bayramı", en: "National Sovereignty and Children's Day", tur: .milli),
        "05-19": OzelGun(anahtar: "19-mayis", tr: "Atatürk'ü Anma, Gençlik ve Spor Bayramı", en: "Commemoration of Atatürk, Youth and Sports Day", tur: .milli),
        "07-15": OzelGun(anahtar: "15-temmuz", tr: "Demokrasi ve Millî Birlik Günü", en: "Democracy and National Unity Day", tur: .anma),
        "08-30": OzelGun(anahtar: "30-agustos", tr: "Zafer Bayramı", en: "Victory Day", tur: .milli),
        "10-28": OzelGun(anahtar: "29-ekim-arife", tr: "Cumhuriyet Bayramı arifesi", en: "Republic Day eve", tur: .milli),
        "10-29": OzelGun(anahtar: "29-ekim", tr: "Cumhuriyet Bayramı", en: "Republic Day", tur: .milli),
        "11-10": OzelGun(anahtar: "10-kasim", tr: "Atatürk'ü Anma Günü", en: "Atatürk Memorial Day", tur: .anma),
    ]

    /// Bugünün özel günü (yoksa nil). Millî günler dinî günlerden önce gelir.
    static func ozelGun(_ simdi: Date = .now) -> OzelGun? {
        let c = istanbul
        let ay = c.component(.month, from: simdi), gun = c.component(.day, from: simdi)
        let m = milli[String(format: "%02d-%02d", ay, gun)]
        let d = diniGun(simdi)
        // Aynı gün millî ve dinî gün (ör. 19 Mayıs 2027 = Kurban Bayramı 4. günü): iki ad birlikte, dinî kural (müzik/kampanya yok) geçerli.
        if let m, let d, d.tur != .ramazan {
            return OzelGun(anahtar: d.anahtar, tr: "\(m.tr) · \(d.tr)", en: "\(m.en) · \(d.en)", tur: .dini)
        }
        return m ?? d
    }

    /// Yalnız dinî gün (Ramazan günleri dahil)
    static func diniGun(_ simdi: Date) -> OzelGun? {
        let c = istanbul
        let ay = c.component(.month, from: simdi), gun = c.component(.day, from: simdi)
        // Diyanet'in yayımladığı yıllar listeden, diğerleri hesapla (Ümmü'l-Kurâ, ±1 gün).
        let yil = c.component(.year, from: simdi)
        if let liste = diyanetDiniGunler[yil] {
            if let g = liste[String(format: "%02d-%02d", ay, gun)] { return g }
            if RamazanVakti.orucGunu(simdi, c) {
                let ilk = c.date(from: RamazanVakti.diyanet[yil]!.ilkOruc)!
                let n = (c.dateComponents([.day], from: c.startOfDay(for: ilk), to: c.startOfDay(for: simdi)).day ?? 0) + 1
                return OzelGun(anahtar: "ramazan", tr: "Ramazan'ın \(n). günü", en: "Ramadan, day \(n)", tur: .ramazan)
            }
            return nil
        }
        var h = Calendar(identifier: .islamicUmmAlQura); h.timeZone = c.timeZone
        let b = h.dateComponents([.month, .day], from: simdi)
        let y = h.dateComponents([.month, .day], from: simdi.addingTimeInterval(86_400))
        guard let ha = b.month, let hg = b.day, let ya = y.month, let yg = y.day else { return nil }
        if ha == 10 && hg <= 3 { return OzelGun(anahtar: "ramazan-bayrami", tr: "Ramazan Bayramı", en: "Eid al-Fitr", tur: .dini) }
        if ha == 12 && (10...13).contains(hg) { return OzelGun(anahtar: "kurban-bayrami", tr: "Kurban Bayramı", en: "Eid al-Adha", tur: .dini) }
        if ha == 9 && ya == 10 { return OzelGun(anahtar: "ramazan-arife", tr: "Ramazan Bayramı arifesi", en: "Eid al-Fitr eve", tur: .dini) }
        if ha == 12 && hg == 9 { return OzelGun(anahtar: "kurban-arife", tr: "Kurban Bayramı arifesi", en: "Eid al-Adha eve", tur: .dini) }
        if ya == 3 && yg == 12 { return OzelGun(anahtar: "mevlid", tr: "Mevlid Kandili", en: "Mawlid night", tur: .dini) }
        if ya == 7 && yg == 27 { return OzelGun(anahtar: "mirac", tr: "Miraç Kandili", en: "Isra and Mi'raj night", tur: .dini) }
        if ya == 8 && yg == 15 { return OzelGun(anahtar: "berat", tr: "Berat Kandili", en: "Bara'at night", tur: .dini) }
        if ya == 9 && yg == 27 { return OzelGun(anahtar: "kadir", tr: "Kadir Gecesi", en: "Laylat al-Qadr", tur: .dini) }
        if ya == 7 && yg <= 7 && c.component(.weekday, from: simdi.addingTimeInterval(86_400)) == 6 {
            return OzelGun(anahtar: "regaib", tr: "Regaib Kandili", en: "Raghaib night", tur: .dini)
        }
        if ha == 1 && hg == 1 { return OzelGun(anahtar: "hicri-yilbasi", tr: "Hicri Yılbaşı", en: "Islamic New Year", tur: .dini) }
        if ha == 1 && hg == 10 { return OzelGun(anahtar: "asure", tr: "Aşure Günü", en: "Day of Ashura", tur: .dini) }
        if ha == 7 && hg == 1 { return OzelGun(anahtar: "uc-aylar", tr: "Üç Ayların Başlangıcı", en: "Start of the three holy months", tur: .dini) }
        if ha == 9 { return OzelGun(anahtar: "ramazan", tr: "Ramazan'ın \(hg). günü", en: "Ramadan, day \(hg)", tur: .ramazan) }
        return nil
    }

    /// Diyanet İşleri Başkanlığı dinî günler takvimi. Kandiller o günün akşamı başlar.
    /// Kaynak: Diyanet 2027 takvimi (Yaşam Rehberi `ogut.js` ile aynı liste).
    static let diyanetDiniGunler: [Int: [String: OzelGun]] = [
        2027: [
            "01-04": OzelGun(anahtar: "mirac", tr: "Miraç Kandili", en: "Isra and Mi'raj night", tur: .dini),
            "01-22": OzelGun(anahtar: "berat", tr: "Berat Kandili", en: "Bara'at night", tur: .dini),
            "03-05": OzelGun(anahtar: "kadir", tr: "Kadir Gecesi", en: "Laylat al-Qadr", tur: .dini),
            "03-08": OzelGun(anahtar: "ramazan-arife", tr: "Ramazan Bayramı arifesi", en: "Eid al-Fitr eve", tur: .dini),
            "03-09": OzelGun(anahtar: "ramazan-bayrami", tr: "Ramazan Bayramı", en: "Eid al-Fitr", tur: .dini),
            "03-10": OzelGun(anahtar: "ramazan-bayrami", tr: "Ramazan Bayramı", en: "Eid al-Fitr", tur: .dini),
            "03-11": OzelGun(anahtar: "ramazan-bayrami", tr: "Ramazan Bayramı", en: "Eid al-Fitr", tur: .dini),
            "05-15": OzelGun(anahtar: "kurban-arife", tr: "Kurban Bayramı arifesi", en: "Eid al-Adha eve", tur: .dini),
            "05-16": OzelGun(anahtar: "kurban-bayrami", tr: "Kurban Bayramı", en: "Eid al-Adha", tur: .dini),
            "05-17": OzelGun(anahtar: "kurban-bayrami", tr: "Kurban Bayramı", en: "Eid al-Adha", tur: .dini),
            "05-18": OzelGun(anahtar: "kurban-bayrami", tr: "Kurban Bayramı", en: "Eid al-Adha", tur: .dini),
            "05-19": OzelGun(anahtar: "kurban-bayrami", tr: "Kurban Bayramı", en: "Eid al-Adha", tur: .dini),
            "06-06": OzelGun(anahtar: "hicri-yilbasi", tr: "Hicri Yılbaşı", en: "Islamic New Year", tur: .dini),
            "06-15": OzelGun(anahtar: "asure", tr: "Aşure Günü", en: "Day of Ashura", tur: .dini),
            "08-13": OzelGun(anahtar: "mevlid", tr: "Mevlid Kandili", en: "Mawlid night", tur: .dini),
            "11-29": OzelGun(anahtar: "uc-aylar", tr: "Üç Ayların Başlangıcı", en: "Start of the three holy months", tur: .dini),
            "12-02": OzelGun(anahtar: "regaib", tr: "Regaib Kandili", en: "Raghaib night", tur: .dini),
            "12-24": OzelGun(anahtar: "mirac", tr: "Miraç Kandili", en: "Isra and Mi'raj night", tur: .dini),
        ],
    ]

    /// 10 Kasım 09:05–09:06 (Türkiye saati): saygı duruşu dakikası.
    static func saygiDurusu(_ simdi: Date = .now) -> Bool {
        let c = istanbul
        let p = c.dateComponents([.month, .day, .hour, .minute], from: simdi)
        return p.month == 11 && p.day == 10 && p.hour == 9 && p.minute == 5
    }
}

/// En yakın özel gün (bugün hariç): millî bayram, anma günü, kandil, bayram ya da Ramazan başlangıcı.
struct SiradakiGun: Equatable { let gun: OzelGun; let kalan: Int }

extension Takvim1923 {
    /// Gün başına bir kez hesaplanır (saat ekranı her saniye çizilir).
    private static var onbellek: (gun: Date, sonuc: SiradakiGun?)?

    static func siradaki(_ simdi: Date = .now) -> SiradakiGun? {
        var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        let bugun = c.startOfDay(for: simdi)
        if let o = onbellek, o.gun == bugun { return o.sonuc }
        let sonuc = hesaplaSiradaki(simdi, c, bugun)
        onbellek = (bugun, sonuc)
        return sonuc
    }

    private static func hesaplaSiradaki(_ simdi: Date, _ c: Calendar, _ bugun: Date) -> SiradakiGun? {
        var onceki = ozelGun(simdi)?.anahtar
        for i in 1...400 {
            let d = c.date(byAdding: .day, value: i, to: bugun)!.addingTimeInterval(12 * 3600)
            guard let oz = ozelGun(d) else { onceki = nil; continue }
            let ayni = oz.anahtar == onceki
            onceki = oz.anahtar
            if ayni || oz.anahtar.contains("arife") { continue }
            if oz.tur == .ramazan {
                if RamazanVakti.orucGunu(d.addingTimeInterval(-86_400), c) { continue }
                return SiradakiGun(gun: OzelGun(anahtar: "ramazan-baslangic", tr: "Ramazan başlangıcı", en: "Start of Ramadan", tur: .dini), kalan: i)
            }
            return SiradakiGun(gun: oz, kalan: i)
        }
        return nil
    }
}

extension OzelGun {
    /// Menü çubuğuna sığan kısa ad
    func kisa(_ dil: Dil) -> String {
        if dil != .tr && dil != .en, let k = Dil.kisaSozluk[anahtar] {
            switch dil { case .az: return k[0]; case .kk: return k[1]; case .uz: return k[2]; default: return k[3] }
        }
        let tr = dil == .tr
        switch anahtar {
        case "mirac": return tr ? "Miraç" : "Mi'raj"
        case "berat": return tr ? "Berat" : "Bara'at"
        case "kadir": return tr ? "Kadir" : "Qadr"
        case "mevlid": return tr ? "Mevlid" : "Mawlid"
        case "regaib": return tr ? "Regaib" : "Raghaib"
        case "ramazan-baslangic", "ramazan": return tr ? "Ramazan" : "Ramadan"
        case "ramazan-bayrami": return tr ? "Bayram" : "Eid"
        case "kurban-bayrami": return tr ? "Kurban" : "Eid al-Adha"
        case "12-mart": return tr ? "12 Mart" : "12 Mar"
        case "18-mart": return tr ? "18 Mart" : "18 Mar"
        case "23-nisan": return tr ? "23 Nisan" : "23 Apr"
        case "19-mayis": return tr ? "19 Mayıs" : "19 May"
        case "15-temmuz": return tr ? "15 Temmuz" : "15 Jul"
        case "30-agustos": return tr ? "30 Ağustos" : "30 Aug"
        case "29-ekim", "29-ekim-arife": return tr ? "29 Ekim" : "29 Oct"
        case "10-kasim": return tr ? "10 Kasım" : "10 Nov"
        case "hicri-yilbasi": return tr ? "Hicri Yılbaşı" : "Hijri New Year"
        case "asure": return tr ? "Aşure" : "Ashura"
        case "uc-aylar": return tr ? "Üç Aylar" : "Holy months"
        default: return ad(dil)
        }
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
    /// "21 gün" / "1 day" / "21 days"
    func gun(_ n: Int) -> String {
        if self == .en { return n == 1 ? "1 day" : "\(n) days" }
        if self == .de { return n == 1 ? "1 Tag" : "\(n) Tage" }
        return "\(n) \(metin(.gun))"
    }
    func metin(_ k: Anahtar) -> String {
        let t: [Anahtar: [Dil: String]] = [
            .gun: [.tr: "gün", .en: "days", .az: "gün", .kk: "күн", .uz: "kun", .de: "Tage"],
            .bayram: [.tr: "29 Ekim'e", .en: "to 29 Oct", .az: "29 Oktyabra", .kk: "29 қазанға", .uz: "29-oktabrga", .de: "bis 29. Okt."],
            .iftar: [.tr: "İftara kalan", .en: "Until iftar", .az: "İftara qalan", .kk: "Ауызашарға дейін", .uz: "Iftorgacha", .de: "Bis zum Iftar"],
            .sahur: [.tr: "Sahura kalan", .en: "Until suhoor", .az: "Səhərə qalan", .kk: "Сәресіге дейін", .uz: "Saharlikkacha", .de: "Bis zum Sahur"],
            .dilSec: [.tr: "Dil seçin", .en: "Choose language", .az: "Dil seçin", .kk: "Тілді таңдаңыз", .uz: "Tilni tanlang", .de: "Sprache wählen"],
        ]
        return t[k]?[self] ?? t[k]?[.en] ?? ""
    }
    enum Anahtar { case gun, bayram, dilSec, iftar, sahur }
}

// MARK: - Altı dilde özel gün adları ve arayüz yazıları (az, kk, uz, de; tr ve en yerinde)
extension Dil {
    /// Türkçe metnin bu dildeki karşılığı (tablo: Turkce → [az, kk, uz, de, en]). Bulunamazsa Türkçe döner.
    func cevir(_ tr: String) -> String {
        if self == .tr { return tr }
        // "Millî gün · Dinî gün" birleşik adlar parça parça çevrilir
        if tr.contains(" · ") { return tr.components(separatedBy: " · ").map { cevir($0) }.joined(separator: " · ") }
        guard let s = Dil.sozluk[tr] else { return tr }
        switch self {
        case .az: return s[0]; case .kk: return s[1]; case .uz: return s[2]; case .de: return s[3]; case .en: return s[4]
        case .tr: return tr
        }
    }

    static let sozluk: [String: [String]] = [
        // Millî günler
        "İstiklal Marşı'nın Kabulü": ["İstiqlal Marşının qəbulu", "Истиклал маршының қабылдануы", "Istiqlol marshining qabul qilinishi", "Annahme der Nationalhymne", "Adoption of the National Anthem"],
        "Çanakkale Zaferi ve Şehitleri Anma Günü": ["Çanaqqala Zəfəri və Şəhidləri Anma Günü", "Шанаққала жеңісі және шейіттерді еске алу күні", "Chanaqqalʼa gʻalabasi va shahidlarni yodlash kuni", "Tag des Sieges von Çanakkale und Gedenken an die Gefallenen", "Çanakkale Victory and Martyrs' Day"],
        "Ulusal Egemenlik ve Çocuk Bayramı": ["Milli Suverenlik və Uşaq Bayramı", "Ұлттық егемендік және балалар мерекесі", "Milliy suverenitet va bolalar bayrami", "Tag der nationalen Souveränität und des Kindes", "National Sovereignty and Children's Day"],
        "Atatürk'ü Anma, Gençlik ve Spor Bayramı": ["Atatürkü Anma, Gənclik və İdman Bayramı", "Ататүрікті еске алу, жастар және спорт мерекесі", "Otaturkni yodlash, yoshlar va sport bayrami", "Gedenken an Atatürk, Tag der Jugend und des Sports", "Commemoration of Atatürk, Youth and Sports Day"],
        "Demokrasi ve Millî Birlik Günü": ["Demokratiya və Milli Birlik Günü", "Демократия және ұлттық бірлік күні", "Demokratiya va milliy birlik kuni", "Tag der Demokratie und der nationalen Einheit", "Democracy and National Unity Day"],
        "Zafer Bayramı": ["Zəfər Bayramı", "Жеңіс мерекесі", "Gʻalaba bayrami", "Tag des Sieges", "Victory Day"],
        "Cumhuriyet Bayramı arifesi": ["Cümhuriyyət Bayramı ərəfəsi", "Республика күнінің қарсаңы", "Respublika bayrami arafasi", "Vorabend des Tags der Republik", "Republic Day eve"],
        "Cumhuriyet Bayramı": ["Cümhuriyyət Bayramı", "Республика күні", "Respublika bayrami", "Tag der Republik", "Republic Day"],
        "Atatürk'ü Anma Günü": ["Atatürkü Anma Günü", "Ататүрікті еске алу күні", "Otaturkni yodlash kuni", "Atatürk-Gedenktag", "Atatürk Memorial Day"],
        // Dinî günler (Diyanet adlarıyla)
        "Üç Ayların Başlangıcı": ["Üç ayların başlanğıcı", "Үш айдың басталуы", "Uch oy boshlanishi", "Beginn der drei heiligen Monate", "Start of the three holy months"],
        "Regaib Kandili": ["Rəğaib gecəsi", "Рағайып түні", "Ragʻoib kechasi", "Regaib-Nacht", "Raghaib night"],
        "Miraç Kandili": ["Merac gecəsi", "Миғраж түні", "Meʼroj kechasi", "Nacht der Himmelfahrt (Miraç)", "Isra and Mi'raj night"],
        "Berat Kandili": ["Bərat gecəsi", "Бараат түні", "Baroat kechasi", "Nacht der Vergebung (Berat)", "Bara'at night"],
        "Ramazan başlangıcı": ["Ramazanın başlanğıcı", "Ораза айының басталуы", "Ramazon boshlanishi", "Beginn des Ramadan", "Start of Ramadan"],
        "Kadir Gecesi": ["Qədr gecəsi", "Қадір түні", "Qadr kechasi", "Nacht der Bestimmung (Kadir)", "Laylat al-Qadr"],
        "Ramazan Bayramı arifesi": ["Ramazan bayramı ərəfəsi", "Ораза айт қарсаңы", "Ramazon hayiti arafasi", "Vorabend des Ramadanfests", "Eid al-Fitr eve"],
        "Ramazan Bayramı": ["Ramazan bayramı", "Ораза айт", "Ramazon hayiti", "Ramadanfest", "Eid al-Fitr"],
        "Kurban Bayramı arifesi": ["Qurban bayramı ərəfəsi", "Құрбан айт қарсаңы", "Qurbon hayiti arafasi", "Vorabend des Opferfests", "Eid al-Adha eve"],
        "Kurban Bayramı": ["Qurban bayramı", "Құрбан айт", "Qurbon hayiti", "Opferfest", "Eid al-Adha"],
        "Hicri Yılbaşı": ["Hicri yeni il", "Һижри жаңа жыл", "Hijriy yangi yil", "Islamisches Neujahr", "Islamic New Year"],
        "Aşure Günü": ["Aşura günü", "Ашура күні", "Ashuro kuni", "Aschura-Tag", "Day of Ashura"],
        "Mevlid Kandili": ["Mövlud gecəsi", "Мәулід түні", "Mavlud kechasi", "Mevlid-Nacht", "Mawlid night"],
        // Arayüz
        "Bugün": ["Bu gün", "Бүгін", "Bugun", "Heute", "Today"],
        "29 Ekim": ["29 Oktyabr", "29 қазан", "29-oktabr", "29. Oktober", "29 October"],
        "İstanbul vakti": ["İstanbul vaxtı", "Стамбул уақыты", "Istanbul vaqti", "Istanbuler Zeit", "Istanbul time"],
        "Aydınlık": ["İşıqlı", "Жарық", "Yorugʻ", "Hell", "Light"],
        "Otomatik": ["Avtomatik", "Автоматты", "Avtomatik", "Automatisch", "Auto"],
        "Koyu": ["Tünd", "Қараңғы", "Qorongʻi", "Dunkel", "Dark"],
        "Temayı uygula (hepsi)": ["Temanı tətbiq et (hamısı)", "Тақырыпты қолдану (барлығы)", "Mavzuni qoʻllash (hammasi)", "Ganzes Design anwenden", "Apply the whole theme"],
        "Klasörü Gece Ufku'ya boya…": ["Qovluğu Gece Ufku rənginə boya…", "Қалтаны Gece Ufku түсіне бояу…", "Jildni Gece Ufku rangiga boʻyash…", "Ordner im Gece-Ufku-Stil färben…", "Paint a folder…"],
        "Her dakika manzara": ["Hər dəqiqə mənzərə", "Әр минут сайын табиғат көрінісі", "Har daqiqada manzara", "Jede Minute eine Landschaft", "A new landscape every minute"],
        "Dil": ["Dil", "Тіл", "Til", "Sprache", "Language"],
        "Çıkış": ["Çıxış", "Шығу", "Chiqish", "Beenden", "Quit"],
        "Saygı duruşu": ["Hörmət sükutu", "Құрмет кідірісі", "Hurmat sukuti", "Schweigeminute", "A minute of silence"],
    ]

    /// Menü çubuğu için kısa adlar (az, kk, uz, de)
    static let kisaSozluk: [String: [String]] = [
        "mirac": ["Merac", "Миғраж", "Meʼroj", "Miraç"], "berat": ["Bərat", "Бараат", "Baroat", "Berat"],
        "kadir": ["Qədr", "Қадір", "Qadr", "Kadir"], "mevlid": ["Mövlud", "Мәулід", "Mavlud", "Mevlid"],
        "regaib": ["Rəğaib", "Рағайып", "Ragʻoib", "Regaib"], "ramazan": ["Ramazan", "Ораза", "Ramazon", "Ramadan"],
        "ramazan-baslangic": ["Ramazan", "Ораза", "Ramazon", "Ramadan"], "ramazan-bayrami": ["Bayram", "Айт", "Hayit", "Fest"],
        "kurban-bayrami": ["Qurban", "Құрбан", "Qurbon", "Opferfest"], "hicri-yilbasi": ["Hicri il", "Һижри жыл", "Hijriy yil", "Neujahr"],
        "asure": ["Aşura", "Ашура", "Ashuro", "Aschura"], "uc-aylar": ["Üç ay", "Үш ай", "Uch oy", "3 Monate"],
        "12-mart": ["12 Mart", "12 наурыз", "12-mart", "12. März"], "18-mart": ["18 Mart", "18 наурыз", "18-mart", "18. März"],
        "23-nisan": ["23 Aprel", "23 сәуір", "23-aprel", "23. Apr"], "19-mayis": ["19 May", "19 мамыр", "19-may", "19. Mai"],
        "15-temmuz": ["15 İyul", "15 шілде", "15-iyul", "15. Juli"], "30-agustos": ["30 Avqust", "30 тамыз", "30-avgust", "30. Aug"],
        "29-ekim": ["29 Oktyabr", "29 қазан", "29-oktabr", "29. Okt"], "29-ekim-arife": ["29 Oktyabr", "29 қазан", "29-oktabr", "29. Okt"],
        "10-kasim": ["10 Noyabr", "10 қараша", "10-noyabr", "10. Nov"],
    ]
}
