import AppKit
import SwiftUI

@main
struct GeceUfkuMenuApp: App {
    @StateObject private var sayac = GunSayaci()
    init() {
        // Penceresi olmadığı için macOS uygulamayı boşta sanıp kapatıyordu (23 Aralık 2026);
        // sayaç, manzara gösterisi ve güncelleyici hep açık kalmalı.
        ProcessInfo.processInfo.disableAutomaticTermination("Gece Ufku menü çubuğunda sürekli çalışır")
        ProcessInfo.processInfo.disableSuddenTermination()
        // Menü çubuğu doluysa yazı kamera çentiğinin altında kalıp görünmüyordu (23 Aralık 2026):
        // ilk açılışta saatin yanına (sağdan 240 pt) yerleşir; kullanıcı sürükleyip taşırsa onun yeri kalır.
        let konumAnahtari = "NSStatusItem Preferred Position Item-0"
        if UserDefaults.standard.object(forKey: konumAnahtari) == nil {
            UserDefaults.standard.set(240.0, forKey: konumAnahtari)
        }
        // Yeni sürüm çıkınca kendiliğinden güncellenir (siteden tekrar indirmek gerekmez)
        Task { @MainActor in Guncelleyici.shared.baslat() }
        // Tema uygulanmışsa manzara gösterisi açılışta kaldığı yerden sürer
        if UserDefaults.standard.bool(forKey: "temaUygulandi") {
            // Mac açılınca kendiliğinden başlasın (girişte açılma kaydı yoksa yenilenir)
            _ = TemaUygulayici.giristeAc()
            Task { @MainActor in ManzaraGosterisi.shared.baslat() }
        }
    }
    var body: some Scene {
        MenuBarExtra {
            MenuIcerik()
        } label: {
            Text(sayac.etiket)
        }
        .menuBarExtraStyle(.window)
    }
}

struct MenuIcerik: View {
    @AppStorage("dil") private var kayitliDil = ""
    @AppStorage("temaUygulandi") private var temaUygulandi = false
    /// "gun" aydınlık, "gece" koyu, "otomatik" macOS'un gün doğumu/batımına göre geçişi.
    @AppStorage("gorunum") private var gorunum = "otomatik"
    @Environment(\.colorScheme) private var sistemRengi
    @State private var dilOnaylandi = false
    @State private var mesaj = ""
    @State private var manzara = ManzaraGosterisi.acik

    var body: some View {
        let dil = Dil(rawValue: kayitliDil)
        let t: Anduv1923.Tema = sistemRengi == .dark ? .gece : .gun
        VStack(alignment: .leading, spacing: 10) {
            if !dilOnaylandi || dil == nil {
                // İlk ekran her açılışta dil sorusudur; önceki seçim işaretli gelir.
                Text("Dil / Language").font(.headline)
                ForEach(Dil.allCases) { d in
                    Button {
                        kayitliDil = d.rawValue; dilOnaylandi = true
                        // İlk kurulumda tema kendiliğinden, tek seferde uygulanır.
                        if !temaUygulandi { temaUygulandi = true; temayiUygula(d) }
                    } label: {
                        HStack {
                            Text(d.rawValue.uppercased()).font(.system(.caption, design: .monospaced).bold())
                                .foregroundStyle(Anduv1923.gok(t))
                            Text(d.ad)
                            Spacer()
                            if d == dil { Image(systemName: "checkmark").foregroundStyle(Anduv1923.al(t)) }
                        }
                    }.buttonStyle(.plain)
                }
            } else if let dil {
                let oz = Takvim1923.ozelGun()
                let bugunku = GunSayaci.bugunku()
                let sira = Takvim1923.siradaki()
                let bayramaKalan = Takvim1923.bayramaKalanGun()
                HStack(spacing: 10) {
                    HilalYildiz(renk: oz?.tur == .anma ? Anduv1923.murekkepSoluk(t) : Anduv1923.al(t)).frame(width: 48, height: 34)
                    VStack(alignment: .leading) {
                        if let b = bugunku {
                            Text(dil.cevir("Bugün")).font(.caption).foregroundStyle(Anduv1923.murekkepSoluk(t))
                            Text(b.ad(dil)).font(.system(size: 18, weight: .bold).width(.condensed)).fixedSize(horizontal: false, vertical: true)
                        } else if let s = sira {
                            Text(dil.gun(s.kalan))
                                .font(.system(size: 22, weight: .bold).width(.condensed))
                            Text(s.gun.ad(dil)).font(.caption).foregroundStyle(Anduv1923.murekkepSoluk(t))
                        }
                    }
                }
                if let s = sira, bugunku != nil {
                    satir(s.gun.ad(dil), dil.gun(s.kalan), t)
                }
                if bayramaKalan > 0, sira?.gun.anahtar != "29-ekim" || bugunku != nil {
                    satir(dil.cevir("29 Ekim"), dil.gun(bayramaKalan), t)
                }
                if let r = RamazanVakti.sayac() {
                    HStack {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(dil.metin(r.tur == .iftar ? .iftar : .sahur))
                                .font(.system(size: 13, weight: .semibold))
                            if RamazanVakti.istanbulda {
                                Text(dil.cevir("İstanbul vakti")).font(.caption2).foregroundStyle(Anduv1923.murekkepSoluk(t))
                            }
                        }
                        Spacer()
                        Text(timerInterval: Date.now...r.hedef, countsDown: true)
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundStyle(Anduv1923.yesil(t))
                    }
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Anduv1923.panelUst(t)))
                }
                if let oz, oz.tur == .ramazan {
                    Text(oz.ad(dil))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Anduv1923.yesil(t))
                }
                Divider()
                Picker("", selection: $gorunum) {
                    Text(dil.cevir("Aydınlık")).tag("gun")
                    Text(dil.cevir("Otomatik")).tag("otomatik")
                    Text(dil.cevir("Koyu")).tag("gece")
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .onChange(of: gorunum) { _, yeni in
                    mesaj = TemaUygulayici.gorunumUygula(yeni) ? "✓" : "✗"
                }
                Button { temayiUygula(dil) } label: { Label(dil.cevir("Temayı uygula (hepsi)"), systemImage: "sparkles") }
                    .buttonStyle(MenuDugme(birincil: true, t: t))
                if !ManzaraGosterisi.shared.manzaralar.isEmpty {
                    Toggle(isOn: $manzara) { Text(dil.cevir("Her dakika manzara")).font(.system(size: 13, weight: .semibold)) }
                        .toggleStyle(.switch)
                        .onChange(of: manzara) { _, yeni in ManzaraGosterisi.acik = yeni }
                }
                Button { klasorBoya() } label: { Label(dil.cevir("Klasörü Gece Ufku'ya boya…"), systemImage: "folder") }
                    .buttonStyle(MenuDugme(t: t))
                HStack(spacing: 8) {
                    Button { dilOnaylandi = false } label: { Label(dil.cevir("Dil"), systemImage: "globe") }
                        .buttonStyle(MenuDugme(t: t))
                    Button { NSApp.terminate(nil) } label: { Label(dil.cevir("Çıkış"), systemImage: "power") }
                        .buttonStyle(MenuDugme(t: t))
                }
                if !mesaj.isEmpty { Text(mesaj).font(.caption).foregroundStyle(Anduv1923.gok(t)) }
                Divider()
                Text("Bir Mr. Anduv! yapımıdır. · 1923").font(.caption2).foregroundStyle(Anduv1923.murekkepSoluk(t))
            }
        }
        .padding(14)
        .frame(width: 280)
        .background(Anduv1923.zemin(t))
        .foregroundStyle(Anduv1923.murekkep(t))
    }

    private func satir(_ ad: String, _ deger: String, _ t: Anduv1923.Tema) -> some View {
        HStack {
            Text(ad).font(.system(size: 12, weight: .semibold)).foregroundStyle(Anduv1923.murekkepSoluk(t))
            Spacer()
            Text(deger).font(.system(size: 12, weight: .bold, design: .monospaced))
        }
    }

    private func kaynak(_ ad: String, _ uzanti: String) -> URL? { Bundle.main.url(forResource: ad, withExtension: uzanti) }

    private func temayiUygula(_ dil: Dil) {
        let r = TemaUygulayici.hepsi(dil: dil, gorunum: gorunum)
        ManzaraGosterisi.shared.baslat()
        mesaj = (r.tamam.isEmpty ? "" : "✓ " + r.tamam.joined(separator: ", "))
            + (r.olmadi.isEmpty ? "" : "\n✗ " + r.olmadi.joined(separator: ", "))
    }

    private func duvarKagidiUygula() {
        guard let url = kaynak("Gece-Ufku-Dinamik", "heic") ?? kaynak("gece-ufku", "png") else { mesaj = "?"; return }
        // Uygulama paketi taşınabilir; dosyayı kalıcı bir yere kopyala.
        let hedefKlasor = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("GeceUfku")
        try? FileManager.default.createDirectory(at: hedefKlasor, withIntermediateDirectories: true)
        let hedef = hedefKlasor.appendingPathComponent(url.lastPathComponent)
        try? FileManager.default.removeItem(at: hedef)
        try? FileManager.default.copyItem(at: url, to: hedef)
        for ekran in NSScreen.screens { try? NSWorkspace.shared.setDesktopImageURL(hedef, for: ekran, options: [:]) }
        mesaj = "✓"
    }

    private func klasorBoya() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true; panel.canChooseFiles = false; panel.allowsMultipleSelection = true
        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK, let ikonURL = kaynak("klasor-gece-ufku", "png"), let ikon = NSImage(contentsOf: ikonURL) else { return }
        let sayi = panel.urls.filter { NSWorkspace.shared.setIcon(ikon, forFile: $0.path, options: []) }.count
        mesaj = "✓ \(sayi)"
    }
}

/// Menüdeki düğmeler: aydınlık ve koyu görünümde her zaman okunur.
struct MenuDugme: ButtonStyle {
    var birincil = false
    var t: Anduv1923.Tema = .gece
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(birincil ? Color.white : Anduv1923.murekkep(t))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12).padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(birincil ? Anduv1923.al(t) : Anduv1923.panelUst(t))
                    .opacity(configuration.isPressed ? 0.75 : 1)
            )
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Anduv1923.cizgi(t), lineWidth: birincil ? 0 : 1))
            .contentShape(Rectangle())
    }
}

/// Menü çubuğu yazısı: gün değişince, saat değişince, Mac uyanınca ve her dakika başında yenilenir
/// (yalnızca açılışta hesaplanırsa Mac kapanmadığı sürece aynı sayıda kalıyordu). Yarım dakikada bir bakılır ki saygı duruşu dakikası kaçmasın.
@MainActor
final class GunSayaci: ObservableObject {
    @Published private(set) var kalan = Takvim1923.bayramaKalanGun()
    /// 10 Kasım 09:05 saygı duruşu dakikası.
    @Published private(set) var saygi = Takvim1923.saygiDurusu()
    /// Ramazan'da iftar/sahur sayacı (yoksa nil).
    @Published private(set) var ramazan = RamazanVakti.sayac()
    /// Bugünün özel günü (Ramazan'ın sıradan günleri hariç) ve en yakın özel gün.
    @Published private(set) var bugun = GunSayaci.bugunku()
    @Published private(set) var siradaki = Takvim1923.siradaki()
    private var gunDamgasi = Takvim1923.tr.startOfDay(for: .now)

    static func bugunku() -> OzelGun? {
        guard let oz = Takvim1923.ozelGun(), oz.tur != .ramazan else { return nil }
        return oz
    }

    /// Menü çubuğu yazısı: saygı duruşu > iftar/sahur > bugünün özel günü > en yakın özel gün > 29 Ekim.
    var etiket: String {
        let dil = Dil(rawValue: UserDefaults.standard.string(forKey: "dil") ?? "") ?? .tr
        if saygi { return "☾ 09:05" }
        if let r = ramazan { return "☾ " + RamazanVakti.kisa(r) }
        if let b = bugun { return "☾ " + b.kisa(dil) }
        if let s = siradaki { return "☾ \(s.gun.kisa(dil)) \(s.kalan)" }
        return "☾ \(kalan)"
    }
    private var gozlemciler: [NSObjectProtocol] = []
    private var zamanlayici: Timer?

    init() {
        if RamazanVakti.donemde() { KonumAlici.shared.iste() }
        let nc = NotificationCenter.default
        gozlemciler.append(nc.addObserver(forName: .NSCalendarDayChanged, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.guncelle() }
        })
        gozlemciler.append(nc.addObserver(forName: NSNotification.Name.NSSystemClockDidChange, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.guncelle() }
        })
        gozlemciler.append(NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.guncelle() }
        })
        // Dakika başlarında (hh:mm:00) yenilenir: 10 Kasım 09:05:00'da saygı duruşu tam zamanında başlar, sayaç dakikayı kaçırmaz.
        let simdi = Date()
        let dakikaBasi = Date(timeIntervalSince1970: (simdi.timeIntervalSince1970 / 60).rounded(.down) * 60 + 60)
        let t = Timer(fire: dakikaBasi, interval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.guncelle() }
        }
        t.tolerance = 0.2
        RunLoop.main.add(t, forMode: .common)
        zamanlayici = t
    }

    func guncelle() {
        let yeni = Takvim1923.bayramaKalanGun()
        if yeni != kalan { kalan = yeni }
        let s = Takvim1923.saygiDurusu()
        if s != saygi { saygi = s }
        if RamazanVakti.donemde() { KonumAlici.shared.iste() }
        let r = RamazanVakti.sayac()
        if r != ramazan || r != nil { ramazan = r }
        let g = Takvim1923.tr.startOfDay(for: .now)
        if g != gunDamgasi {
            gunDamgasi = g
            bugun = GunSayaci.bugunku()
            siradaki = Takvim1923.siradaki()
        }
    }
}
