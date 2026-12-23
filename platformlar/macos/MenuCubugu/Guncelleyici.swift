import AppKit
import Foundation

/// Kendini güncelleme: kullanıcı siteden tekrar indirip kurmak zorunda kalmaz.
/// Açılışta ve 6 saatte bir yalnız Gece Ufku'nun kendi Release'ine (turkiye-yuzyil, macos-paket) bakar;
/// daha yeni derleme varsa indirir, paket kimliğini ve derleme numarasını denetler, uygulamayı yerinde değiştirip yeniden açar.
/// Hiçbir veri gönderilmez; yalnız iki dosya okunur. Ekran koruyucu kuruluysa o da yenilenir.
@MainActor
final class Guncelleyici {
    static let shared = Guncelleyici()
    private static let kok = "https://github.com/emreanduv/turkiye-yuzyil/releases/download/macos-paket/"
    private var zamanlayici: Timer?
    private var suruyor = false

    static var buDerleme: Int { Int(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0") ?? 0 }

    func baslat() {
        Task { await denetle() }
        let t = Timer(timeInterval: 6 * 3600, repeats: true) { _ in Task { @MainActor in await Guncelleyici.shared.denetle() } }
        t.tolerance = 600
        RunLoop.main.add(t, forMode: .common)
        zamanlayici = t
    }

    func denetle() async {
        guard !suruyor, let surumURL = URL(string: Self.kok + "surum.txt") else { return }
        suruyor = true; defer { suruyor = false }
        do {
            let (veri, yanit) = try await URLSession.shared.data(from: surumURL)
            guard (yanit as? HTTPURLResponse)?.statusCode == 200,
                  let uzak = Int(String(decoding: veri, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)),
                  uzak > Self.buDerleme else { return }
            try await kur(uzak)
        } catch {
            // Ağ yoksa ya da yer yazılamıyorsa sessizce bir dahaki sefere
        }
    }

    private func kur(_ uzak: Int) async throws {
        let fm = FileManager.default
        let gecici = fm.temporaryDirectory.appendingPathComponent("GeceUfku-\(uzak)-\(UUID().uuidString)")
        try fm.createDirectory(at: gecici, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: gecici) }
        guard let zipURL = URL(string: Self.kok + "Gece-Ufku-Menu.app.zip") else { return }
        let (indirilen, yanit) = try await URLSession.shared.download(from: zipURL)
        guard (yanit as? HTTPURLResponse)?.statusCode == 200 else { return }
        let zip = gecici.appendingPathComponent("app.zip")
        try fm.moveItem(at: indirilen, to: zip)
        guard calistir("/usr/bin/ditto", ["-x", "-k", zip.path, gecici.appendingPathComponent("yeni").path]) else { return }
        let yeni = gecici.appendingPathComponent("yeni/Gece Ufku.app")
        // Paket gerçekten bizim ve beklenen derleme mi
        guard let b = Bundle(url: yeni), b.bundleIdentifier == Bundle.main.bundleIdentifier,
              Int(b.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "") == uzak else { return }
        let mevcut = Bundle.main.bundleURL
        // Uygulama salt okunur yerden (indirilenler karantinası, disk kalıbı) çalışıyorsa dokunulmaz
        guard fm.isWritableFile(atPath: mevcut.deletingLastPathComponent().path), !mevcut.path.contains("AppTranslocation") else { return }
        let yedek = gecici.appendingPathComponent("eski.app")
        try fm.moveItem(at: mevcut, to: yedek)
        guard calistir("/usr/bin/ditto", [yeni.path, mevcut.path]) else {
            try? fm.moveItem(at: yedek, to: mevcut)   // geri al
            return
        }
        _ = calistir("/usr/bin/xattr", ["-dr", "com.apple.quarantine", mevcut.path])
        ekranKoruyucuyuYenile(yeni)
        // Yeni sürümü aç, bu süreci kapat
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", "sleep 1; /usr/bin/open \"$0\"", mevcut.path]
        try p.run()
        NSApp.terminate(nil)
    }

    /// Ekran koruyucu daha önce kurulduysa yeni sürümdeki kopyayla değiştirilir.
    private func ekranKoruyucuyuYenile(_ yeniUygulama: URL) {
        let fm = FileManager.default
        let hedef = fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Screen Savers/Gece Ufku.saver")
        let kaynak = yeniUygulama.appendingPathComponent("Contents/Resources/Gece Ufku.saver")
        guard fm.fileExists(atPath: hedef.path), fm.fileExists(atPath: kaynak.path) else { return }
        try? fm.removeItem(at: hedef)
        _ = calistir("/usr/bin/ditto", [kaynak.path, hedef.path])
    }

    private func calistir(_ yol: String, _ argumanlar: [String]) -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: yol)
        p.arguments = argumanlar
        do { try p.run(); p.waitUntilExit(); return p.terminationStatus == 0 } catch { return false }
    }
}
