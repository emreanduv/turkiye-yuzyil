import AppKit
import SwiftUI

@main
struct GeceUfkuMenuApp: App {
    @StateObject private var sayac = GunSayaci()
    var body: some Scene {
        MenuBarExtra {
            MenuIcerik()
        } label: {
            Text("☾ \(sayac.kalan)")
        }
        .menuBarExtraStyle(.window)
    }
}

struct MenuIcerik: View {
    @AppStorage("dil") private var kayitliDil = ""
    @AppStorage("temaUygulandi") private var temaUygulandi = false
    @State private var dilOnaylandi = false
    @State private var mesaj = ""

    var body: some View {
        let dil = Dil(rawValue: kayitliDil)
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
                                .foregroundStyle(Anduv1923.gok())
                            Text(d.ad)
                            Spacer()
                            if d == dil { Image(systemName: "checkmark").foregroundStyle(Anduv1923.al()) }
                        }
                    }.buttonStyle(.plain)
                }
            } else if let dil {
                HStack(spacing: 10) {
                    HilalYildiz().frame(width: 34, height: 34)
                    VStack(alignment: .leading) {
                        Text("\(Takvim1923.bayramaKalanGun()) \(dil.metin(.gun))")
                            .font(.system(size: 22, weight: .bold).width(.condensed))
                        Text(dil.metin(.bayram)).font(.caption).foregroundStyle(Anduv1923.murekkepSoluk())
                    }
                }
                Divider()
                Button { temayiUygula(dil) } label: { Label(dil == .tr ? "Temayı uygula (hepsi)" : "Apply the whole theme", systemImage: "sparkles") }
                    .buttonStyle(MenuDugme(birincil: true))
                Button { klasorBoya() } label: { Label(dil == .tr ? "Klasörü Gece Ufku'ya boya…" : "Paint a folder…", systemImage: "folder") }
                    .buttonStyle(MenuDugme())
                HStack(spacing: 8) {
                    Button { dilOnaylandi = false } label: { Label(dil == .tr ? "Dil" : "Language", systemImage: "globe") }
                        .buttonStyle(MenuDugme())
                    Button { NSApp.terminate(nil) } label: { Label(dil == .tr ? "Çıkış" : "Quit", systemImage: "power") }
                        .buttonStyle(MenuDugme())
                }
                if !mesaj.isEmpty { Text(mesaj).font(.caption).foregroundStyle(Anduv1923.gok()) }
                Divider()
                Text("Bir Mr. Anduv! yapımıdır. · 1923").font(.caption2).foregroundStyle(Anduv1923.murekkepSoluk())
            }
        }
        .padding(14)
        .frame(width: 280)
        .background(Anduv1923.zemin())
        .foregroundStyle(Anduv1923.murekkep())
        .environment(\.colorScheme, .dark)
    }

    private func kaynak(_ ad: String, _ uzanti: String) -> URL? { Bundle.main.url(forResource: ad, withExtension: uzanti) }

    private func temayiUygula(_ dil: Dil) {
        let r = TemaUygulayici.hepsi(dil: dil)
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

/// Menüdeki düğmeler: sistemin açık/koyu temasından bağımsız, her zaman okunur.
struct MenuDugme: ButtonStyle {
    var birincil = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12).padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(birincil ? Anduv1923.al() : Anduv1923.panelUst())
                    .opacity(configuration.isPressed ? 0.75 : 1)
            )
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Anduv1923.cizgi(), lineWidth: birincil ? 0 : 1))
            .contentShape(Rectangle())
    }
}

/// Menü çubuğundaki 29 Ekim sayacı: gün değişince, Mac uyanınca ve her 10 dakikada bir yenilenir
/// (yalnızca açılışta hesaplanırsa Mac kapanmadığı sürece aynı sayıda kalıyordu).
@MainActor
final class GunSayaci: ObservableObject {
    @Published private(set) var kalan = Takvim1923.bayramaKalanGun()
    private var gozlemciler: [NSObjectProtocol] = []
    private var zamanlayici: Timer?

    init() {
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
        zamanlayici = Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.guncelle() }
        }
    }

    func guncelle() {
        let yeni = Takvim1923.bayramaKalanGun()
        if yeni != kalan { kalan = yeni }
    }
}
