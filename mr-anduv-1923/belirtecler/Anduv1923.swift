// Mr. Anduv! 1923 tasarım belirteçleri — araclar/belirtec.py tarafından üretildi, elle düzenlemeyin.
import SwiftUI

public enum Anduv1923 {
    public enum Tema { case gece, gun }

    /// Sayfa ve ekran arka planı. Gece: Pardus yüzyıl duvar kağıdının en koyu laciverti.
    public static func zemin(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.0549, green: 0.0784, blue: 0.1569) : Color(red: 0.9569, green: 0.9608, blue: 0.9725) }
    /// Kartlar, tablolar, FM2010 tarzı içerik panelleri.
    public static func panel(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.0941, green: 0.1333, blue: 0.2549) : Color(red: 1.0000, green: 1.0000, blue: 1.0000) }
    /// Tablo başlık satırları, seçili satır, sekme çubuğu zemini.
    public static func panelUst(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.1333, green: 0.1882, blue: 0.3529) : Color(red: 0.9098, green: 0.9216, blue: 0.9490) }
    /// Panel kenarları ve satır ayırıcıları (dekoratif; metin taşımaz).
    public static func cizgi(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.1804, green: 0.2471, blue: 0.4471) : Color(red: 0.8039, green: 0.8275, blue: 0.8784) }
    /// Kimlik rengi — kaynak duvar kağıdının gece laciverti. Büyük alanlar, kapaklar, saat kadranı zemini. Üstünde metin: murekkep-ters.
    public static func lacivert(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.1176, green: 0.1647, blue: 0.3098) : Color(red: 0.1176, green: 0.1647, blue: 0.3098) }
    /// Kimlik rengi — Türk bayrağının resmî kırmızısı (#E30A17). Birincil buton, canlı skor, aktif sekme çizgisi, hilal-yıldız. Üstünde metin: al-ustu.
    public static func al(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.8902, green: 0.0392, blue: 0.0902) : Color(red: 0.7843, green: 0.0627, blue: 0.1804) }
    /// Al ve bordo dolguların üstündeki metin ve ikon.
    public static func alUstu(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 1.0000, green: 1.0000, blue: 1.0000) : Color(red: 1.0000, green: 1.0000, blue: 1.0000) }
    /// Kırmızı METİN (yenilgi, hata, kırmızı kart) panel üstünde; gece 5.6:1, gün 5.9:1.
    public static func alMetin(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 1.0000, green: 0.4196, blue: 0.4196) : Color(red: 0.7843, green: 0.0627, blue: 0.1804) }
    /// Kimlik rengi — haritanın gölge tonu. Başlık bantları, ikincil vurgu dolguları; üstünde al-ustu (7.7:1).
    public static func bordo(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.6314, green: 0.1176, blue: 0.1843) : Color(red: 0.6314, green: 0.1176, blue: 0.1843) }
    /// Pardus ikonlarının gök mavisi. Bağlantılar, seçili durum, odak halkası, bilgi; panel üstünde metin olarak 6.1:1 / 4.6:1.
    public static func gok(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.1529, green: 0.6863, blue: 0.8510) : Color(red: 0.0588, green: 0.4980, blue: 0.6510) }
    /// Yıldız ve 1923 imzası vurgusu, kupa, uyarı. Gece metin 10.3:1; gün metin 5.1:1. Dolgu olarak kullanıldığında üstüne lacivert-metin.
    public static func altin(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 1.0000, green: 0.8000, blue: 0.0000) : Color(red: 0.5412, green: 0.4157, blue: 0.0000) }
    /// Galibiyet, başarı, yükselen değer (Borsa). Kırmızıdan açıklık farkıyla da ayrılır; yalnız renge güvenme, ok/işaret ekle.
    public static func yesil(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.2353, green: 0.7804, blue: 0.6078) : Color(red: 0.1176, green: 0.4980, blue: 0.3843) }
    /// Ana metin; zemin/panel/panel-ust üstünde ≥11:1.
    public static func murekkep(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.9490, green: 0.9569, blue: 0.9725) : Color(red: 0.0706, green: 0.1020, blue: 0.2000) }
    /// İkincil metin, etiketler, tablo başlıkları; panel ve panel-ust üstünde ≥6:1.
    public static func murekkepSoluk(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.6627, green: 0.7020, blue: 0.8000) : Color(red: 0.2902, green: 0.3333, blue: 0.4510) }
    /// Lacivert dolgu üstündeki metin (her iki temada).
    public static func murekkepTers(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 1.0000, green: 1.0000, blue: 1.0000) : Color(red: 1.0000, green: 1.0000, blue: 1.0000) }
    /// Altın ve gök dolgularının üstündeki metin (11.4:1 / 7.2:1).
    public static func lacivertMetin(_ t: Tema = .gece) -> Color { t == .gece ? Color(red: 0.0706, green: 0.1020, blue: 0.2000) : Color(red: 0.0706, green: 0.1020, blue: 0.2000) }

    public static let bosluk1: CGFloat = 4
    public static let bosluk2: CGFloat = 8
    public static let bosluk3: CGFloat = 12
    public static let bosluk4: CGFloat = 16
    public static let bosluk6: CGFloat = 24
    public static let bosluk8: CGFloat = 32
    public static let koseK: CGFloat = 4
    public static let koseO: CGFloat = 8
    public static let koseB: CGFloat = 16
}
