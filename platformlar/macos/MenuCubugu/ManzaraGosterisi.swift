import AppKit

/// Manzara gösterisi: MrAnduvOS'taki gibi duvar kâğıdı Gece Ufku'yla başlar, her dakika bir manzaraya geçer.
/// Manzaralar MrAnduvOS'tan gelir (derlemede platformlar/araclar/manzaralar.sh); menüden kapatılır.
@MainActor
final class ManzaraGosterisi {
    static let shared = ManzaraGosterisi()
    private var zamanlayici: Timer?
    private var sira = 0

    static var acik: Bool {
        get { UserDefaults.standard.object(forKey: "manzaraGosterisi") as? Bool ?? true }
        set {
            UserDefaults.standard.set(newValue, forKey: "manzaraGosterisi")
            if newValue { shared.baslat() } else { shared.durdur(); _ = TemaUygulayici.duvarKagidi() }
        }
    }

    /// Uygulamanın içindeki manzaralar (manzara-*.jpg), ad sırasıyla.
    var manzaralar: [URL] {
        (Bundle.main.urls(forResourcesWithExtension: "jpg", subdirectory: nil) ?? [])
            .filter { $0.lastPathComponent.hasPrefix("manzara-") }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    /// Gösteri açıksa her dakika bir sonraki resme geçer; sıra 0 her zaman Gece Ufku'dur.
    func baslat() {
        durdur()
        guard ManzaraGosterisi.acik, !manzaralar.isEmpty else { return }
        _ = TemaUygulayici.duvarKagidi()
        let t = Timer(timeInterval: 60, repeats: true) { _ in
            Task { @MainActor in
                guard ManzaraGosterisi.acik, ManzaraGosterisi.shared.zamanlayici != nil else { return }
                ManzaraGosterisi.shared.ilerle()
            }
        }
        t.tolerance = 2
        RunLoop.main.add(t, forMode: .common)
        zamanlayici = t
    }

    func durdur() {
        zamanlayici?.invalidate()
        zamanlayici = nil
        sira = 0
    }

    private func ilerle() {
        let liste = manzaralar
        guard !liste.isEmpty else { return }
        sira = (sira + 1) % (liste.count + 1)
        if sira == 0 {
            _ = TemaUygulayici.duvarKagidi()
        } else {
            for ekran in NSScreen.screens {
                try? NSWorkspace.shared.setDesktopImageURL(liste[sira - 1], for: ekran, options: [.imageScaling: NSImageScaling.scaleProportionallyUpOrDown.rawValue, .allowClipping: true])
            }
        }
    }
}
