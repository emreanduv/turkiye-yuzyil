import AppKit
import SwiftUI

@main
struct GeceUfkuMenuApp: App {
    @AppStorage("dil") private var dil = ""
    var body: some Scene {
        MenuBarExtra {
            MenuIcerik()
        } label: {
            Text("☾ \(Takvim1923.bayramaKalanGun())")
        }
        .menuBarExtraStyle(.window)
    }
}

struct MenuIcerik: View {
    @AppStorage("dil") private var kayitliDil = ""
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
                Button(dil == .tr ? "Duvar kağıdını uygula" : "Apply wallpaper") { duvarKagidiUygula() }
                Button(dil == .tr ? "Klasörü Gece Ufku'ya boya…" : "Paint a folder…") { klasorBoya() }
                Button(dil == .tr ? "Dil" : "Language") { dilOnaylandi = false }
                Button(dil == .tr ? "Çıkış" : "Quit") { NSApp.terminate(nil) }
                if !mesaj.isEmpty { Text(mesaj).font(.caption).foregroundStyle(Anduv1923.gok()) }
                Divider()
                Text("Bir Mr. Anduv! yapımıdır. · 1923").font(.caption2).foregroundStyle(Anduv1923.murekkepSoluk())
            }
        }
        .padding(14)
        .frame(width: 260)
        .background(Anduv1923.zemin())
        .foregroundStyle(Anduv1923.murekkep())
    }

    private func kaynak(_ ad: String, _ uzanti: String) -> URL? { Bundle.main.url(forResource: ad, withExtension: uzanti) }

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
