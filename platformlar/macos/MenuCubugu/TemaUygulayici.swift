import AppKit
import ServiceManagement

/// "Temayı uygula": Mac'e Gece Ufku'nun tamamını tek seferde uygular.
/// Duvar kağıdı (dinamik), koyu görünüm, kırmızı vurgu rengi, ekran koruyucu ve girişte açılma.
@MainActor
enum TemaUygulayici {
    struct Sonuc { var tamam: [String] = []; var olmadi: [String] = [] }

    static func hepsi(dil: Dil, gorunum: String) -> Sonuc {
        let tr = dil == .tr
        var s = Sonuc()
        func kaydet(_ ok: Bool, _ ad: String) { ok ? s.tamam.append(ad) : s.olmadi.append(ad) }
        kaydet(duvarKagidi(), tr ? "Duvar kağıdı" : "Wallpaper")
        let gAd = ["gun": tr ? "Aydınlık görünüm" : "Light mode", "gece": tr ? "Koyu görünüm" : "Dark mode"][gorunum] ?? (tr ? "Otomatik görünüm" : "Auto appearance")
        kaydet(gorunumUygula(gorunum), gAd)
        kaydet(kirmiziVurgu(), tr ? "Kırmızı vurgu" : "Red accent")
        kaydet(ekranKoruyucu(), tr ? "Ekran koruyucu" : "Screen saver")
        kaydet(giristeAc(), tr ? "Açılışta başlat" : "Open at login")
        return s
    }

    /// Dinamik .heic'i kalıcı bir yere kopyalayıp bütün ekranlara koyar.
    static func duvarKagidi() -> Bool {
        guard let url = Bundle.main.url(forResource: "Gece-Ufku-Dinamik", withExtension: "heic")
                ?? Bundle.main.url(forResource: "gece-ufku", withExtension: "png") else { return false }
        let klasor = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("GeceUfku")
        try? FileManager.default.createDirectory(at: klasor, withIntermediateDirectories: true)
        let hedef = klasor.appendingPathComponent(url.lastPathComponent)
        try? FileManager.default.removeItem(at: hedef)
        guard (try? FileManager.default.copyItem(at: url, to: hedef)) != nil else { return false }
        var ok = true
        for ekran in NSScreen.screens {
            do { try NSWorkspace.shared.setDesktopImageURL(hedef, for: ekran, options: [:]) } catch { ok = false }
        }
        return ok
    }

    /// Görünüm: "gun" aydınlık, "gece" koyu, "otomatik" macOS'un gün doğumu/batımına göre geçişi.
    /// İlk seferde macOS "System Events" izni sorar; bir kez onaylanır.
    static func gorunumUygula(_ g: String) -> Bool {
        let otomatik = g == "otomatik"
        _ = calistir("/usr/bin/defaults", ["write", "-g", "AppleInterfaceStyleSwitchesAutomatically", "-bool", otomatik ? "true" : "false"])
        let koyu: Bool
        switch g {
        case "gece": koyu = true
        case "gun": koyu = false
        default:
            // Otomatik: macOS geçişi devralana kadar saate göre hemen doğru görünüme geç.
            let saat = Calendar.current.component(.hour, from: Date())
            koyu = saat < 7 || saat >= 19
        }
        var hata: NSDictionary?
        NSAppleScript(source: "tell application \"System Events\" to tell appearance preferences to set dark mode to \(koyu)")?
            .executeAndReturnError(&hata)
        return hata == nil
    }

    /// Sistem vurgu ve vurgulama rengi: kırmızı.
    static func kirmiziVurgu() -> Bool {
        let a = calistir("/usr/bin/defaults", ["write", "-g", "AppleAccentColor", "-int", "0"])
        let b = calistir("/usr/bin/defaults", ["write", "-g", "AppleHighlightColor", "1.000000 0.733333 0.721569 Red"])
        let dn = DistributedNotificationCenter.default()
        dn.postNotificationName(NSNotification.Name("AppleColorPreferencesChangedNotification"), object: nil, userInfo: nil, deliverImmediately: true)
        dn.postNotificationName(NSNotification.Name("AppleAquaColorVariantChanged"), object: nil, userInfo: nil, deliverImmediately: true)
        return a && b
    }

    /// Uygulamanın içindeki ekran koruyucuyu ~/Library/Screen Savers'a kurar ve seçer.
    static func ekranKoruyucu() -> Bool {
        guard let kaynak = Bundle.main.url(forResource: "Gece Ufku", withExtension: "saver") else { return false }
        let klasor = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Screen Savers")
        try? FileManager.default.createDirectory(at: klasor, withIntermediateDirectories: true)
        let hedef = klasor.appendingPathComponent("Gece Ufku.saver")
        try? FileManager.default.removeItem(at: hedef)
        guard (try? FileManager.default.copyItem(at: kaynak, to: hedef)) != nil else { return false }
        _ = calistir("/usr/bin/defaults", ["-currentHost", "write", "com.apple.screensaver", "moduleDict", "-dict",
                                          "moduleName", "Gece Ufku", "path", hedef.path, "type", "0"])
        return true
    }

    /// Mac açılınca menü çubuğu uygulaması kendiliğinden başlar (sayaç hep güncel kalır).
    static func giristeAc() -> Bool {
        do { if SMAppService.mainApp.status != .enabled { try SMAppService.mainApp.register() }; return true }
        catch { return false }
    }

    @discardableResult
    private static func calistir(_ yol: String, _ arg: [String]) -> Bool {
        let p = Process(); p.executableURL = URL(fileURLWithPath: yol); p.arguments = arg
        do { try p.run(); p.waitUntilExit(); return p.terminationStatus == 0 } catch { return false }
    }
}
