// Gece Ufku denetim testleri. Çalıştırma: platformlar/macos/Testler/calistir.sh
// Her satır ChatGPT'nin bağımsız denetimindeki (turkiye-yuzyil #6) bir kabul ölçütüdür.
import Adhan
import CoreLocation
import Foundation

var hata = 0, gecen = 0
func kontrol(_ ad: String, _ kosul: Bool, _ ayrinti: @autoclosure () -> String = "") {
    if kosul { gecen += 1 } else { hata += 1; print("✗ \(ad) \(ayrinti())") }
}
var ist = Calendar(identifier: .gregorian)
ist.timeZone = TimeZone(identifier: "Europe/Istanbul")!
func an(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ dk: Int = 0, _ sn: Int = 0) -> Date {
    ist.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: dk, second: sn))!
}

// K-02 · Sıradaki gün: Kadir'den sonra sahte "Ramazan 1" yok
for (d, anahtar, kalan) in [(an(2026, 12, 14), "mirac", 21), (an(2027, 2, 7), "ramazan-baslangic", 1),
                            (an(2027, 3, 4), "kadir", 1), (an(2027, 3, 5), "ramazan-bayrami", 4),
                            (an(2027, 3, 6), "ramazan-bayrami", 3), (an(2027, 1, 3), "mirac", 1),
                            (an(2027, 1, 5), "berat", 17)] {
    let s = Takvim1923.siradaki(d)
    kontrol("K-02 \(d) → \(anahtar) \(kalan)", s?.gun.anahtar == anahtar && s?.kalan == kalan, "bulunan: \(String(describing: s))")
}

// K-03 · İzin yokken kayıtlı (eski) konum kullanılmaz; silme bütün kaydı kaldırır
let ud = UserDefaults.standard
ud.set(39.93, forKey: "konumEnlem"); ud.set(32.86, forKey: "konumBoylam"); ud.set(Date().timeIntervalSince1970, forKey: "konumZaman")
kontrol("K-03 izin verilmemiş makinede kayıt varken İstanbul", RamazanVakti.izinVar || RamazanVakti.istanbulda, "konum: \(RamazanVakti.konum)")
RamazanVakti.konumSil()
kontrol("K-03 konumSil üç anahtarı da siler", ["konumEnlem", "konumBoylam", "konumZaman"].allSatisfy { ud.object(forKey: $0) == nil })
kontrol("K-03 kayıt yokken İstanbul", RamazanVakti.istanbulda)
kontrol("K-03 kayıt yokken konum bayat sayılır (yeniden istenir)", RamazanVakti.konumBayat)

// K-04 · Vakit gelmeden 0:00 görünmez
let hedef = an(2027, 2, 10, 18, 0, 0)
for (sn, beklenen) in [(61.0, "0:02"), (60.0, "0:01"), (59.0, "0:01"), (30.0, "0:01"), (1.0, "0:01"), (0.0, "0:00")] {
    let y = RamazanVakti.kisa(RamazanVakti.Sayac(tur: .iftar, hedef: hedef), hedef.addingTimeInterval(-sn))
    kontrol("K-04 iftara \(Int(sn)) sn → \(beklenen)", y == beklenen, "çıkan: \(y)")
}
// Sahur/iftar geçişleri (İstanbul, 10 Şubat 2027)
let k = RamazanVakti.istanbul
let v = RamazanVakti.vakit(an(2027, 2, 10), k)!
kontrol("K-04 imsaktan 1 sn önce sahur", RamazanVakti.sayac(v.imsak.addingTimeInterval(-1), k, ist)?.tur == .sahur)
kontrol("K-04 imsakta iftar", RamazanVakti.sayac(v.imsak, k, ist)?.tur == .iftar)
kontrol("K-04 akşamdan 1 sn önce iftar", RamazanVakti.sayac(v.aksam.addingTimeInterval(-1), k, ist)?.tur == .iftar)
kontrol("K-04 akşamda ertesi günün sahuru", RamazanVakti.sayac(v.aksam, k, ist)?.tur == .sahur)
let son = RamazanVakti.vakit(an(2027, 3, 8), k)!
kontrol("K-04 8 Mart akşamından sonra sayaç yok (bayram)", RamazanVakti.sayac(son.aksam.addingTimeInterval(60), k, ist) == nil)
let ilk = RamazanVakti.vakit(an(2027, 2, 7), k)!
kontrol("K-04 7 Şubat akşamdan önce sayaç yok", RamazanVakti.sayac(ilk.aksam.addingTimeInterval(-60), k, ist) == nil)
kontrol("K-04 7 Şubat akşamından sonra ilk sahur", RamazanVakti.sayac(ilk.aksam.addingTimeInterval(60), k, ist)?.tur == .sahur)

// K-05 · Mac/saat (adhan-swift) ile telefon (adhan-js) birebir: 81 il × 29 oruç günü × 6 vakit
let yol = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "vakitler-81-il-ramazan-2027.json"
let satirlar = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: yol))) as! [[Any]]
var esit = 0, fark = 0, enBuyuk = 0.0
for s in satirlar {
    let lat = (s[1] as! NSNumber).doubleValue, lon = (s[2] as! NSNumber).doubleValue
    let y = (s[3] as! NSNumber).intValue, a = (s[4] as! NSNumber).intValue, g = (s[5] as! NSNumber).intValue
    let pt = PrayerTimes(coordinates: Coordinates(latitude: lat, longitude: lon),
                         date: DateComponents(year: y, month: a, day: g), calculationParameters: CalculationMethod.turkey.params)!
    let swift = [pt.fajr, pt.sunrise, pt.dhuhr, pt.asr, pt.maghrib, pt.isha].map { $0.timeIntervalSince1970 }
    for i in 0..<6 {
        let js = (s[6 + i] as! NSNumber).doubleValue
        let f = abs(swift[i] - js)
        if f < 1 { esit += 1 } else { fark += 1; enBuyuk = max(enBuyuk, f); if fark <= 5 { print("  fark \(s[0]) \(y)-\(a)-\(g) vakit \(i): \(f) sn") } }
    }
    // Mac'in kendi fonksiyonu da aynı imsak ve akşamı vermeli
    let m = RamazanVakti.vakit(an(y, a, g), CLLocationCoordinate2D(latitude: lat, longitude: lon))!
    if abs(m.imsak.timeIntervalSince1970 - swift[0]) >= 1 || abs(m.aksam.timeIntervalSince1970 - swift[4]) >= 1 { fark += 1 }
}
print("K-05 karşılaştırma: \(esit) eşit, \(fark) farklı (en büyük \(Int(enBuyuk)) sn) · \(satirlar.count) il-gün")
kontrol("K-05 telefon ve Mac/saat vakitleri birebir (\(esit)/\(satirlar.count * 6))", fark == 0 && esit == satirlar.count * 6)

// K-05 (ikinci yarı) · Diyanet'in yayımladığı İstanbul vakitleri, 14 Aralık 2026: 06:42 08:14 13:04 15:22 17:43 19:10
let pd = PrayerTimes(coordinates: Coordinates(latitude: k.latitude, longitude: k.longitude),
                     date: DateComponents(year: 2026, month: 12, day: 14), calculationParameters: CalculationMethod.turkey.params)!
let fmt = DateFormatter(); fmt.timeZone = ist.timeZone; fmt.dateFormat = "HH:mm"
let bizim = [pd.fajr, pd.sunrise, pd.dhuhr, pd.asr, pd.maghrib, pd.isha].map(fmt.string)
let diyanet = ["06:42", "08:14", "13:04", "15:22", "17:43", "19:10"]
print("Diyanet İstanbul 14.12.2026: \(diyanet.joined(separator: " ")) · hesap: \(bizim.joined(separator: " "))")
func dk(_ s: String) -> Int { let p = s.split(separator: ":").map { Int($0)! }; return p[0] * 60 + p[1] }
kontrol("K-05 Diyanet İstanbul ±1 dk", zip(bizim, diyanet).allSatisfy { abs(dk($0) - dk($1)) <= 1 }, "\(bizim)")

// Ö-01 · Ö-03 · M-02
for (a, g, anahtar) in [(6, 6, "hicri-yilbasi"), (6, 15, "asure"), (11, 29, "uc-aylar")] {
    kontrol("Ö-01 2027-\(a)-\(g) \(anahtar)", Takvim1923.ozelGun(an(2027, a, g))?.anahtar == anahtar)
}
let mayis19 = Takvim1923.ozelGun(an(2027, 5, 19))
kontrol("Ö-03 19 Mayıs 2027 iki adı birlikte taşır, dinî kural", mayis19?.tur == .dini && (mayis19?.tr.contains("·") ?? false), "\(String(describing: mayis19))")
kontrol("M-02 1 day / 2 days", Dil.en.gun(1) == "1 day" && Dil.en.gun(2) == "2 days", "\(Dil.en.gun(1)) \(Dil.en.gun(2))")

print("\(gecen) geçti, \(hata) kaldı")
exit(hata == 0 ? 0 : 1)
