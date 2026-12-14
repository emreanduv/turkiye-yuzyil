import Adhan
import CoreLocation
import Foundation

/// Ramazan'da iftar ve sahur sayacı.
/// Vakitler Yaşam Rehberi ile aynı hesaptan gelir: adhan, "Turkey" yöntemi (imsak 18°, yatsı 17°, Diyanet temkinleri).
/// Resmî takvimle 1–2 dakika fark olabilir. Konum yoksa İstanbul kullanılır.
enum RamazanVakti {
    enum Tur { case iftar, sahur }
    struct Sayac: Equatable { let tur: Tur; let hedef: Date }

    static let istanbul = CLLocationCoordinate2D(latitude: 41.0082, longitude: 28.9784)

    /// Diyanet takvimi: ilk oruç günü ve Ramazan Bayramı'nın 1. günü. Listede olmayan yıllar Ümmü'l-Kurâ ile hesaplanır.
    static let diyanet: [Int: (ilkOruc: DateComponents, bayram: DateComponents)] = [
        2027: (DateComponents(year: 2027, month: 2, day: 8), DateComponents(year: 2027, month: 3, day: 9)),
    ]

    /// Konum izni şu an verili mi
    static var izinVar: Bool {
        let s = CLLocationManager().authorizationStatus
        return s != .notDetermined && s != .denied && s != .restricted
    }

    /// Kayıtlı konum yalnız izin hâlâ veriliyken ve 3 günden eskiyse değil kullanılır; yoksa İstanbul.
    /// (İzin kaldırılınca eski konumla hesap yapılmaz.)
    static var konum: CLLocationCoordinate2D {
        let d = UserDefaults.standard
        guard izinVar, d.object(forKey: "konumEnlem") != nil,
              Date().timeIntervalSince1970 - d.double(forKey: "konumZaman") < 3 * 86_400 else { return istanbul }
        return CLLocationCoordinate2D(latitude: d.double(forKey: "konumEnlem"), longitude: d.double(forKey: "konumBoylam"))
    }
    /// İstanbul vakitleri mi kullanılıyor (sayaçta belirtmek için)
    static var istanbulda: Bool { konum.latitude == istanbul.latitude && konum.longitude == istanbul.longitude }

    static func konumKaydet(_ k: CLLocationCoordinate2D) {
        let d = UserDefaults.standard
        d.set(k.latitude, forKey: "konumEnlem")
        d.set(k.longitude, forKey: "konumBoylam")
        d.set(Date().timeIntervalSince1970, forKey: "konumZaman")
    }
    static func konumSil() {
        for k in ["konumEnlem", "konumBoylam", "konumZaman"] { UserDefaults.standard.removeObject(forKey: k) }
    }
    /// Kayıtlı konum 6 saatten eskiyse yenilenir (her yenilemede konum istenmez).
    static var konumBayat: Bool {
        Date().timeIntervalSince1970 - UserDefaults.standard.double(forKey: "konumZaman") > 6 * 3600
    }

    static func orucGunu(_ gun: Date, _ cal: Calendar = Takvim1923.tr) -> Bool {
        let y = cal.component(.year, from: gun)
        if let r = diyanet[y], let b = cal.date(from: r.ilkOruc), let e = cal.date(from: r.bayram) {
            let g = cal.startOfDay(for: gun)
            return g >= b && g < e
        }
        var h = Calendar(identifier: .islamicUmmAlQura); h.timeZone = cal.timeZone
        return h.component(.month, from: gun) == 9
    }

    /// İmsak ve akşam vakti.
    static func vakit(_ gun: Date, _ k: CLLocationCoordinate2D = konum) -> (imsak: Date, aksam: Date)? {
        let comps = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: gun)
        guard let pt = PrayerTimes(coordinates: Coordinates(latitude: k.latitude, longitude: k.longitude),
                                   date: comps, calculationParameters: CalculationMethod.turkey.params) else { return nil }
        return (pt.fajr, pt.maghrib)
    }

    /// Şu an geçerli sayaç: oruç günü imsaktan önce sahur, imsakla akşam arası iftar,
    /// akşamdan sonra ertesi gün de oruçsa sahur. Ramazan dışında nil.
    static func sayac(_ simdi: Date = .now, _ k: CLLocationCoordinate2D = konum, _ cal: Calendar = Takvim1923.tr) -> Sayac? {
        guard let v = vakit(simdi, k) else { return nil }
        if orucGunu(simdi, cal) {
            if simdi < v.imsak { return Sayac(tur: .sahur, hedef: v.imsak) }
            if simdi < v.aksam { return Sayac(tur: .iftar, hedef: v.aksam) }
        }
        if simdi >= v.aksam, let yarin = cal.date(byAdding: .day, value: 1, to: simdi), orucGunu(yarin, cal),
           let vy = vakit(yarin, k) {
            return Sayac(tur: .sahur, hedef: vy.imsak)
        }
        return nil
    }

    /// Ramazan'a bir gün kala ya da Ramazan içindeyken true (konum izni yalnız bu dönemde istenir).
    static func donemde(_ simdi: Date = .now, _ cal: Calendar = Takvim1923.tr) -> Bool {
        guard let yarin = cal.date(byAdding: .day, value: 1, to: simdi) else { return false }
        return orucGunu(simdi, cal) || orucGunu(yarin, cal)
    }

    /// "03:12" biçiminde kalan süre (menü çubuğu için).
    static func kisa(_ s: Sayac, _ simdi: Date = .now) -> String {
        // Yukarı yuvarlanır: vakit girmeden "0:00" görünmez (son dakikada "0:01").
        let sn = s.hedef.timeIntervalSince(simdi)
        let dk = sn <= 0 ? 0 : Int((sn / 60).rounded(.up))
        return String(format: "%d:%02d", dk / 60, dk % 60)
    }
}

/// Konum izni ve tek seferlik konum alma (yalnız Ramazan döneminde çağrılır).
final class KonumAlici: NSObject, CLLocationManagerDelegate {
    static let shared = KonumAlici()
    private let yonetici = CLLocationManager()
    override init() {
        super.init()
        yonetici.delegate = self
        yonetici.desiredAccuracy = kCLLocationAccuracyKilometer
    }
    func iste() {
        guard RamazanVakti.konumBayat || !RamazanVakti.izinVar else { return }
        switch yonetici.authorizationStatus {
        case .notDetermined: yonetici.requestWhenInUseAuthorization()
        case .denied, .restricted: break
        default: yonetici.requestLocation()
        }
    }
    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        // İzin kaldırıldıysa kayıtlı konum silinir; vakitler İstanbul'a döner.
        if m.authorizationStatus == .denied || m.authorizationStatus == .restricted { RamazanVakti.konumSil(); return }
        if m.authorizationStatus != .notDetermined && m.authorizationStatus != .denied && m.authorizationStatus != .restricted {
            m.requestLocation()
        }
    }
    func locationManager(_ m: CLLocationManager, didUpdateLocations l: [CLLocation]) {
        if let k = l.last?.coordinate { RamazanVakti.konumKaydet(k) }
    }
    func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {}
}
