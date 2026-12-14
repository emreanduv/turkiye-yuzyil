import SwiftUI
import WidgetKit

struct Giris: TimelineEntry {
    let date: Date
    let kalan: Int
    let yas: Int
    let oran: Double
}

struct Saglayici: TimelineProvider {
    func placeholder(in context: Context) -> Giris { giris(.now) }
    func getSnapshot(in context: Context, completion: @escaping (Giris) -> Void) { completion(giris(.now)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Giris>) -> Void) {
        let cal = Calendar.current
        let yarin = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: .now)!)
        completion(Timeline(entries: [giris(.now)], policy: .after(yarin)))
    }
    private func giris(_ d: Date) -> Giris {
        Giris(date: d, kalan: Takvim1923.bayramaKalanGun(d), yas: Takvim1923.cumhuriyetYasi(d), oran: Takvim1923.yilOrani(d))
    }
}

private var dil: Dil {
    Dil(rawValue: Locale.current.language.languageCode?.identifier ?? "en") ?? .en
}

struct KomplikasyonGorunumu: View {
    @Environment(\.widgetFamily) private var aile
    let g: Giris
    var body: some View {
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
                    Text("★ 1923 · \(g.yas)").font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Anduv1923.altin())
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
