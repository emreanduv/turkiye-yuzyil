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

    /// Kayıtlı konum (uygulama konum izni aldıysa), yoksa İstanbul.
    static var konum: CLLocationCoordinate2D {
        let d = UserDefaults.standard
        guard d.object(forKey: "konumEnlem") != nil else { return istanbul }
        return CLLocationCoordinate2D(latitude: d.double(forKey: "konumEnlem"), longitude: d.double(forKey: "konumBoylam"))
    }
    static func konumKaydet(_ k: CLLocationCoordinate2D) {
        UserDefaults.standard.set(k.latitude, forKey: "konumEnlem")
        UserDefaults.standard.set(k.longitude, forKey: "konumBoylam")
    }

    static func orucGunu(_ gun: Date, _ cal: Calendar = .current) -> Bool {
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
    static func sayac(_ simdi: Date = .now, _ k: CLLocationCoordinate2D = konum, _ cal: Calendar = .current) -> Sayac? {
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
    static func donemde(_ simdi: Date = .now, _ cal: Calendar = .current) -> Bool {
        guard let yarin = cal.date(byAdding: .day, value: 1, to: simdi) else { return false }
        return orucGunu(simdi, cal) || orucGunu(yarin, cal)
    }

    /// "03:12" biçiminde kalan süre (menü çubuğu için).
    static func kisa(_ s: Sayac, _ simdi: Date = .now) -> String {
        let dk = max(0, Int(s.hedef.timeIntervalSince(simdi) / 60))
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
        switch yonetici.authorizationStatus {
        case .notDetermined: yonetici.requestWhenInUseAuthorization()
        case .denied, .restricted: break
        default: yonetici.requestLocation()
        }
    }
    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        if m.authorizationStatus != .notDetermined && m.authorizationStatus != .denied && m.authorizationStatus != .restricted {
            m.requestLocation()
        }
    }
    func locationManager(_ m: CLLocationManager, didUpdateLocations l: [CLLocation]) {
        if let k = l.last?.coordinate { RamazanVakti.konumKaydet(k) }
    }
    func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {}
}
