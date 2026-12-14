import AppKit
import SwiftUI

@main
struct GeceUfkuMenuApp: App {
    @StateObject private var sayac = GunSayaci()
    var body: some Scene {
        MenuBarExtra {
            MenuIcerik()
        } label: {
            Text(sayac.saygi ? "☾ 09:05" : sayac.ramazan.map { "☾ " + RamazanVakti.kisa($0) } ?? "☾ \(sayac.kalan)")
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
                HStack(spacing: 10) {
                    HilalYildiz(renk: oz?.tur == .anma ? Anduv1923.murekkepSoluk(t) : Anduv1923.al(t)).frame(width: 48, height: 34)
                    VStack(alignment: .leading) {
                        Text("\(Takvim1923.bayramaKalanGun()) \(dil.metin(.gun))")
                            .font(.system(size: 22, weight: .bold).width(.condensed))
                        Text(dil.metin(.bayram)).font(.caption).foregroundStyle(Anduv1923.murekkepSoluk(t))
                    }
                }
                if let r = RamazanVakti.sayac() {
                    HStack {
                        Text(dil.metin(r.tur == .iftar ? .iftar : .sahur))
                            .font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Text(timerInterval: Date.now...r.hedef, countsDown: true)
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundStyle(Anduv1923.yesil(t))
                    }
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Anduv1923.panelUst(t)))
                }
                if let oz {
                    Text(oz.ad(dil))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(oz.tur == .milli ? Anduv1923.altin(t) : oz.tur == .anma ? Anduv1923.murekkepSoluk(t) : Anduv1923.yesil(t))
                }
                Divider()
                Picker("", selection: $gorunum) {
                    Text(dil == .tr ? "Aydınlık" : "Light").tag("gun")
                    Text(dil == .tr ? "Otomatik" : "Auto").tag("otomatik")
                    Text(dil == .tr ? "Koyu" : "Dark").tag("gece")
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .onChange(of: gorunum) { _, yeni in
                    mesaj = TemaUygulayici.gorunumUygula(yeni) ? "✓" : "✗"
                }
                Button { temayiUygula(dil) } label: { Label(dil == .tr ? "Temayı uygula (hepsi)" : "Apply the whole theme", systemImage: "sparkles") }
                    .buttonStyle(MenuDugme(birincil: true, t: t))
                Button { klasorBoya() } label: { Label(dil == .tr ? "Klasörü Gece Ufku'ya boya…" : "Paint a folder…", systemImage: "folder") }
                    .buttonStyle(MenuDugme(t: t))
                HStack(spacing: 8) {
                    Button { dilOnaylandi = false } label: { Label(dil == .tr ? "Dil" : "Language", systemImage: "globe") }
                        .buttonStyle(MenuDugme(t: t))
                    Button { NSApp.terminate(nil) } label: { Label(dil == .tr ? "Çıkış" : "Quit", systemImage: "power") }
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

    private func kaynak(_ ad: String, _ uzanti: String) -> URL? { Bundle.main.url(forResource: ad, withExtension: uzanti) }

    private func temayiUygula(_ dil: Dil) {
        let r = TemaUygulayici.hepsi(dil: dil, gorunum: gorunum)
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

/// Menü çubuğundaki 29 Ekim sayacı: gün değişince, Mac uyanınca ve her 10 dakikada bir yenilenir
/// (yalnızca açılışta hesaplanırsa Mac kapanmadığı sürece aynı sayıda kalıyordu). Yarım dakikada bir bakılır ki saygı duruşu dakikası kaçmasın.
@MainActor
final class GunSayaci: ObservableObject {
    @Published private(set) var kalan = Takvim1923.bayramaKalanGun()
    /// 10 Kasım 09:05 saygı duruşu dakikası.
    @Published private(set) var saygi = Takvim1923.saygiDurusu()
    /// Ramazan'da iftar/sahur sayacı (yoksa nil).
    @Published private(set) var ramazan = RamazanVakti.sayac()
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
        zamanlayici = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.guncelle() }
        }
    }

    func guncelle() {
        let yeni = Takvim1923.bayramaKalanGun()
        if yeni != kalan { kalan = yeni }
        let s = Takvim1923.saygiDurusu()
        if s != saygi { saygi = s }
        if RamazanVakti.donemde() { KonumAlici.shared.iste() }
        let r = RamazanVakti.sayac()
        if r != ramazan || r != nil { ramazan = r }
    }
}
