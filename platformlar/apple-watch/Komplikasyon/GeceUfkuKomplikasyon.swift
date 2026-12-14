import CoreLocation
import SwiftUI
import WidgetKit

struct Giris: TimelineEntry {
    let date: Date
    let kalan: Int
    let yas: Int
    let oran: Double
    var ramazan: RamazanVakti.Sayac? = nil
    var siradaki: SiradakiGun? = nil
}

struct Saglayici: TimelineProvider {
    func placeholder(in context: Context) -> Giris { giris(.now) }
    func getSnapshot(in context: Context, completion: @escaping (Giris) -> Void) { completion(giris(.now)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Giris>) -> Void) {
        let cal = Calendar.current
        let yarin = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: .now)!)
        var girisler = [giris(.now)]
        // Ramazan'da sahur → iftar → sahur geçişleri için ayrı girişler (sayaç saniyesi saniyesine akar).
        if RamazanVakti.donemde() {
            var t = Date.now
            for _ in 0..<3 {
                guard let s = RamazanVakti.sayac(t, konum) else { break }
                t = s.hedef.addingTimeInterval(1)
                girisler.append(giris(t))
            }
        }
        completion(Timeline(entries: girisler, policy: .after(min(yarin, girisler.last!.date.addingTimeInterval(60)))))
    }
    private var konum: CLLocationCoordinate2D { CLLocationManager().location?.coordinate ?? RamazanVakti.konum }
    private func giris(_ d: Date) -> Giris {
        Giris(date: d, kalan: Takvim1923.bayramaKalanGun(d), yas: Takvim1923.cumhuriyetYasi(d), oran: Takvim1923.yilOrani(d),
              ramazan: RamazanVakti.sayac(d, konum), siradaki: Takvim1923.siradaki(d))
    }
}

private var dil: Dil {
    Dil(rawValue: Locale.current.language.languageCode?.identifier ?? "en") ?? .en
}

struct KomplikasyonGorunumu: View {
    @Environment(\.widgetFamily) private var aile
    let g: Giris
    var body: some View {
        if let r = g.ramazan { ramazanGorunumu(r) } else { normal }
    }

    /// Ramazan'da iftar/sahur sayacı.
    @ViewBuilder private func ramazanGorunumu(_ r: RamazanVakti.Sayac) -> some View {
        let etiket = dil.metin(r.tur == .iftar ? .iftar : .sahur)
        switch aile {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Text(r.tur == .iftar ? "☾" : "✦").font(.system(size: 11))
                    Text(r.hedef, style: .timer).font(.system(size: 12, weight: .bold)).monospacedDigit()
                        .multilineTextAlignment(.center)
                }
            }
            .widgetAccentable()
        case .accessoryCorner:
            Text(r.hedef, style: .timer).font(.system(size: 12, weight: .bold)).monospacedDigit()
                .widgetLabel { Text(etiket) }
        case .accessoryInline:
            Text("☾ \(etiket) ") + Text(r.hedef, style: .timer)
        default:
            VStack(alignment: .leading, spacing: 0) {
                Text(etiket).font(.system(size: 13, weight: .semibold))
                Text(r.hedef, style: .timer)
                    .font(.system(size: 26, weight: .bold).width(.condensed)).monospacedDigit()
                    .widgetAccentable()
                Text(r.hedef, style: .time).font(.system(size: 11)).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var normal: some View {
        switch aile {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    HilalYildiz(renk: Takvim1923.ozelGun(g.date)?.tur == .anma ? .gray : Anduv1923.al()).frame(width: 25, height: 18)
                    Text("\(g.kalan)").font(.system(size: 16, weight: .bold).width(.condensed)).monospacedDigit()
                    Text("29.10").font(.system(size: 8, weight: .semibold)).opacity(0.75)
                }
            }
            .widgetAccentable()
        case .accessoryCorner:
            HilalYildiz(renk: Takvim1923.ozelGun(g.date)?.tur == .anma ? .gray : Anduv1923.al())
                .padding(6)
                .widgetLabel {
                    Gauge(value: g.oran) { Text("1923") }
                        .tint(Anduv1923.al())
                }
        case .accessoryInline:
            Text("★ 1923 · \(g.kalan) \(dil.metin(.gun)) \(dil.metin(.bayram))")
        default: // accessoryRectangular
            HStack(spacing: 8) {
                HilalYildiz(renk: Takvim1923.ozelGun(g.date)?.tur == .anma ? .gray : Anduv1923.al()).frame(width: 42, height: 30)
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(g.kalan) \(dil.metin(.gun))")
                        .font(.system(size: 20, weight: .bold).width(.condensed))
                        .widgetAccentable()
                    Text(dil.metin(.bayram)).font(.system(size: 12, weight: .semibold))
                    if let s = g.siradaki, s.gun.anahtar != "29-ekim" {
                        Text("\(s.gun.kisa(dil)) · \(s.kalan) \(dil.metin(.gun))").font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Anduv1923.altin()).lineLimit(1).minimumScaleFactor(0.7)
                    } else {
                        Text("★ 1923 · \(g.yas)").font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Anduv1923.altin())
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }
}

@main
struct GeceUfkuKomplikasyon: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "GeceUfku1923", provider: Saglayici()) { g in
            KomplikasyonGorunumu(g: g)
                .containerBackground(for: .widget) { Anduv1923.lacivert() }
        }
        .configurationDisplayName("Gece Ufku 1923")
        .description("Mr. Anduv!")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline, .accessoryCorner])
    }
}
