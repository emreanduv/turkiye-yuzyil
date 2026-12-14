import SwiftUI

@main
struct GeceUfkuApp: App {
    var body: some Scene {
        WindowGroup { KokGorunum() }
    }
}

/// İlk ekran her açılışta dil sorusudur; önceki seçim işaretli gelir.
struct KokGorunum: View {
    @AppStorage("dil") private var kayitliDil: String = ""
    @State private var dilSecildi = false
    var body: some View {
        if dilSecildi, let dil = Dil(rawValue: kayitliDil) {
            AnaEkran(dil: dil)
        } else {
            DilSecimi(secili: Dil(rawValue: kayitliDil)) { d in
                kayitliDil = d.rawValue
                dilSecildi = true
            }
        }
    }
}

struct DilSecimi: View {
    var secili: Dil?
    var sec: (Dil) -> Void
    var body: some View {
        List {
            Section {
                ForEach(Dil.allCases) { d in
                    Button { sec(d) } label: {
                        HStack {
                            Text(d.rawValue.uppercased())
                                .font(.system(.caption2, design: .monospaced).weight(.bold))
                                .foregroundStyle(Anduv1923.gok())
                            Text(d.ad)
                            Spacer()
                            if d == secili { Image(systemName: "checkmark").foregroundStyle(Anduv1923.al()) }
                        }
                    }
                }
            } header: {
                Text("Dil / Language").font(.headline)
            }
        }
        .containerBackground(Anduv1923.lacivert().gradient, for: .navigation)
    }
}

struct AnaEkran: View {
    let dil: Dil
    var body: some View {
        icerik.onAppear { if RamazanVakti.donemde() { KonumAlici.shared.iste() } }
    }
    private var icerik: some View {
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            ZStack {
                Image("GeceUfku").resizable().scaledToFill().ignoresSafeArea()
                LinearGradient(colors: [.clear, Anduv1923.zemin().opacity(0.85)], startPoint: .center, endPoint: .bottom)
                    .ignoresSafeArea()
                VStack(spacing: 4) {
                    HStack {
                        Text(ctx.date, format: .dateTime.weekday(.abbreviated).day())
                            .foregroundStyle(Anduv1923.gok())
                        Spacer()
                        Text("★ 1923").foregroundStyle(Anduv1923.altin())
                    }
                    .font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Text(ctx.date, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
                        .font(.system(size: 52, weight: .bold).width(.condensed))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.6), radius: 6, y: 3)
                    HStack(spacing: 6) {
                        Text("\(Takvim1923.bayramaKalanGun(ctx.date))")
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundStyle(Anduv1923.murekkep())
                        Text("\(dil.metin(.gun)) \(dil.metin(.bayram))")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Anduv1923.murekkepSoluk())
                    }
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Anduv1923.zemin().opacity(0.7), in: RoundedRectangle(cornerRadius: 10))
                    if let r = RamazanVakti.sayac(ctx.date) {
                        HStack(spacing: 6) {
                            Text(dil.metin(r.tur == .iftar ? .iftar : .sahur))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Anduv1923.murekkepSoluk())
                            Text(r.hedef, style: .timer)
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundStyle(Anduv1923.yesil())
                        }
                    }
                    if Takvim1923.ozelGun(ctx.date) == nil, let s = Takvim1923.siradaki(ctx.date) {
                        Text("\(s.gun.ad(dil)) · \(s.kalan) \(dil.metin(.gun))")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Anduv1923.murekkepSoluk())
                            .multilineTextAlignment(.center)
                    }
                    if let oz = Takvim1923.ozelGun(ctx.date) {
                        Text(oz.ad(dil))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(oz.tur == .milli ? Anduv1923.altin() : oz.tur == .anma ? Anduv1923.murekkepSoluk() : Anduv1923.yesil())
                            .multilineTextAlignment(.center)
                    }
                    Text("Bir Mr. Anduv! yapımıdır.")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(Anduv1923.murekkepSoluk())
                }
                .padding(.horizontal, 6)
            }
        }
    }
}
