import AppKit
import CryptoKit
import Darwin
import Foundation
import OSLog

/// Otomatik güncelleme yalnız imzalı bildirim + aynı Developer ID ile yapılır.
/// Önceki sürüm ad-hoc ise güvenli geçiş için bir kez doğrulanmış kurulum gerekir.
@MainActor
final class Guncelleyici {
    static let shared = Guncelleyici()
    private static let kok = "https://github.com/emreanduv/turkiye-yuzyil/releases/download/macos-paket/"
    private static let gunluk = Logger(subsystem: "com.anduv.geceufku.menu", category: "Guncelleyici")
    private var zamanlayici: Timer?
    private var suruyor = false

    static var buDerleme: Int { Int(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "") ?? 0 }

    func baslat() {
        guard zamanlayici == nil else { return }
        Task { await denetle() }
        let t = Timer(timeInterval: 6 * 3600, repeats: true) { _ in Task { @MainActor in await Guncelleyici.shared.denetle() } }
        t.tolerance = 600
        RunLoop.main.add(t, forMode: .common)
        zamanlayici = t
    }

    func denetle() async {
        guard !suruyor else { return }
        suruyor = true; defer { suruyor = false }
        let mevcut = Bundle.main.bundleURL.standardizedFileURL
        let derleme = Self.buDerleme
        guard let metin = Bundle.main.object(forInfoDictionaryKey: "GeceUfkuUpdatePublicKey") as? String,
              let ham = Data(base64Encoded: metin),
              let anahtar = try? Curve25519.Signing.PublicKey(rawRepresentation: ham) else {
            Self.gunluk.notice("Güncelleme anahtarı yok; doğrulanmış kurulum gerekli.")
            return
        }
        do {
            // Yayıncı ve konum denetimi indirmeden önce; yönetici yetkisi istenmez.
            let takim = try await Task.detached { try GuncellemeDosyalari.yayinci(mevcut) }.value
            let ayar = URLSessionConfiguration.ephemeral
            ayar.requestCachePolicy = .reloadIgnoringLocalCacheData
            ayar.timeoutIntervalForRequest = 30
            ayar.timeoutIntervalForResource = 300
            let oturum = URLSession(configuration: ayar, delegate: GuncellemeYonu(), delegateQueue: nil)
            defer { oturum.finishTasksAndInvalidate() }
            let bildirimURL = URL(string: Self.kok + "guncelleme.json")!
            let (veri, yanit) = try await oturum.data(from: bildirimURL)
            guard GuncellemeYonu.gecerli(yanit), veri.count <= 4096 else { throw GuncellemeHatasi.bildirim }
            let b = try JSONDecoder().decode(GuncellemeBildirimi.self, from: veri)
            guard b.derleme > derleme else { return }
            guard b.dogrula(anahtar: anahtar, mevcut: derleme) else { throw GuncellemeHatasi.bildirim }
            let zipURL = URL(string: Self.kok + "Gece-Ufku-Menu-\(b.derleme).app.zip")!
            let (zip, zipYanit) = try await oturum.download(from: zipURL)
            guard GuncellemeYonu.gecerli(zipYanit) else { throw GuncellemeHatasi.bildirim }
            // Aynı diskte hazırlanmış, doğrulanmış iki paket atomik olarak yer değiştirir.
            let yedek = try await Task.detached {
                try GuncellemeDosyalari.kur(zip: zip, bildirim: b, mevcut: mevcut, takim: takim)
            }.value
            do {
                // Eski süreç açılmaya engel olmasın. Başlatma hatasında atomik geri alma.
                let ayar = NSWorkspace.OpenConfiguration()
                ayar.activates = false
                ayar.createsNewApplicationInstance = true
                let yeni = try await NSWorkspace.shared.openApplication(at: mevcut, configuration: ayar)
                guard yeni.processIdentifier != getpid(), !yeni.isTerminated else { throw GuncellemeHatasi.acilis }
            } catch {
                do {
                    try GuncellemeDosyalari.degistir(mevcut, yedek)
                    try? FileManager.default.removeItem(at: yedek.deletingLastPathComponent())
                } catch {
                    Self.gunluk.error("Geri alma başarısız; yedek korunuyor: \(yedek.path, privacy: .private)")
                }
                throw GuncellemeHatasi.acilis
            }
            // Açılış yanıtı sağlık testi değildir: eski paket bilinçli olarak saklanır.
            // Kurulu ekran koruyucu da yalnız yeni uygulamanın içindeki doğrulanmış paketten yenilenir.
            await Task.detached { GuncellemeDosyalari.ekranKoruyucuyuYenile(mevcut, derleme: b.derleme, takim: takim) }.value
            Self.gunluk.notice("Yeni sürüm başlatıldı. Geri dönüş kopyası: \(yedek.path, privacy: .private)")
            NSApp.terminate(nil)
        } catch {
            Self.gunluk.error("Otomatik güncelleme kurulmadı: \(String(describing: error), privacy: .public)")
        }
    }
}

private enum GuncellemeHatasi: Error {
    case konum, yayinci, bildirim, ozet, paket, acilis
}

private final class GuncellemeYonu: NSObject, URLSessionTaskDelegate {
    // GitHub Release yönlendirmelerinin yalnız bilinen HTTPS CDN'lerine izin ver.
    private static let sunucular: Set<String> = ["github.com", "release-assets.githubusercontent.com",
                                                "objects.githubusercontent.com", "github-releases.githubusercontent.com"]
    private static func izinli(_ url: URL?) -> Bool {
        guard let url, url.scheme == "https", url.port == nil, url.user == nil, url.password == nil,
              let host = url.host else { return false }
        if host == "github.com" {
            return url.path.hasPrefix("/emreanduv/turkiye-yuzyil/releases/download/macos-paket/")
        }
        return sunucular.contains(host)
    }
    static func gecerli(_ yanit: URLResponse) -> Bool {
        (yanit as? HTTPURLResponse)?.statusCode == 200 && izinli(yanit.url)
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(Self.izinli(request.url) ? request : nil)
    }
}

private enum GuncellemeDosyalari {
    private static let kimlik = "com.anduv.geceufku.menu"
    private static let saverKimlik = "com.anduv.geceufku.saver"

    static func yayinci(_ mevcut: URL) throws -> String {
        let fm = FileManager.default
        guard mevcut.path == mevcut.resolvingSymlinksInPath().path, !mevcut.path.contains("/AppTranslocation/"),
              fm.isWritableFile(atPath: mevcut.deletingLastPathComponent().path),
              fm.isWritableFile(atPath: mevcut.path) else { throw GuncellemeHatasi.konum }
        // -d yalnız bilgi verir; alt satırda asıl imza doğrulaması yapılır.
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/codesign")
        p.arguments = ["-d", "--verbose=4", mevcut.path]
        let pipe = Pipe()
        p.standardError = pipe
        p.standardOutput = FileHandle.nullDevice
        try p.run()
        let metin = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        p.waitUntilExit()
        guard p.terminationStatus == 0,
              let satir = metin.split(separator: "\n").first(where: { $0.hasPrefix("TeamIdentifier=") }) else {
            throw GuncellemeHatasi.yayinci
        }
        let takim = String(satir.dropFirst("TeamIdentifier=".count))
        guard takim.range(of: "^[A-Z0-9]{10}$", options: .regularExpression) != nil,
              imzaGecerli(mevcut, kimlik: kimlik, takim: takim),
              calistir("/usr/sbin/spctl", ["--assess", "--type", "execute", mevcut.path]) else {
            throw GuncellemeHatasi.yayinci
        }
        return takim
    }

    private static func imzaGecerli(_ paket: URL, kimlik: String, takim: String) -> Bool {
        let kosul = "anchor apple generic and identifier \"\(kimlik)\" and certificate leaf[field.1.2.840.113635.100.6.1.13] exists and certificate leaf[subject.OU] = \"\(takim)\""
        return calistir("/usr/bin/codesign", ["--verify", "--deep", "--strict", "--all-architectures", paket.path])
            && calistir("/usr/bin/codesign", ["--verify", "--strict", "--all-architectures", "-R", kosul, paket.path])
    }

    static func kur(zip: URL, bildirim b: GuncellemeBildirimi, mevcut: URL, takim: String) throws -> URL {
        let fm = FileManager.default
        // Eski paket hiçbir an silinmez. Staging uygulamanın ebeveyninde ve 0700.
        let klasor = mevcut.deletingLastPathComponent().appendingPathComponent(".GeceUfku-guncelle-\(UUID().uuidString)")
        try fm.createDirectory(at: klasor, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        var degisti = false
        defer { if !degisti { try? fm.removeItem(at: klasor) } }
        let arsiv = klasor.appendingPathComponent("app.zip")
        try fm.moveItem(at: zip, to: arsiv)
        let boyut = try arsiv.resourceValues(forKeys: [.fileSizeKey]).fileSize
        guard boyut == b.boyut,
              GuncellemeBildirimi.ozet(try Data(contentsOf: arsiv, options: .mappedIfSafe)) == b.sha256 else {
            throw GuncellemeHatasi.ozet
        }
        let yeni = klasor.appendingPathComponent("Gece Ufku.app")
        guard calistir("/usr/bin/ditto", ["-x", "-k", arsiv.path, klasor.path]),
              yeni.path == yeni.resolvingSymlinksInPath().path,
              let paket = Bundle(url: yeni), paket.bundleIdentifier == kimlik,
              Int(paket.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "") == b.derleme,
              imzaGecerli(yeni, kimlik: kimlik, takim: takim),
              calistir("/usr/sbin/spctl", ["--assess", "--type", "execute", yeni.path]) else {
            throw GuncellemeHatasi.paket
        }
        // Atomik swap: başarısızlıkta iki yol da değişmez; başarılıysa yeni yolu eski sürüm tutar.
        let plist = mevcut.appendingPathComponent("Contents/Info.plist")
        guard let info = try PropertyListSerialization.propertyList(from: Data(contentsOf: plist), format: nil) as? [String: Any],
              let guncel = Int(info["CFBundleVersion"] as? String ?? ""), guncel < b.derleme else {
            throw GuncellemeHatasi.paket
        }
        try fm.removeItem(at: arsiv)
        try degistir(mevcut, yeni)
        degisti = true
        return yeni
    }

    static func degistir(_ a: URL, _ b: URL) throws {
        let sonuc = a.path.withCString { ap in b.path.withCString { bp in renamex_np(ap, bp, UInt32(RENAME_SWAP)) } }
        if sonuc != 0 { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno)) }
    }

    static func ekranKoruyucuyuYenile(_ uygulama: URL, derleme: Int, takim: String) {
        let fm = FileManager.default
        let hedef = fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Screen Savers/Gece Ufku.saver")
        let kaynak = uygulama.appendingPathComponent("Contents/Resources/Gece Ufku.saver")
        guard fm.fileExists(atPath: hedef.path), hedef.path == hedef.resolvingSymlinksInPath().path,
              let b = Bundle(url: kaynak), b.bundleIdentifier == saverKimlik,
              Int(b.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "") == derleme,
              imzaGecerli(kaynak, kimlik: saverKimlik, takim: takim) else { return }
        let klasor = hedef.deletingLastPathComponent().appendingPathComponent(".GeceUfku-saver-\(UUID().uuidString)")
        do {
            try fm.createDirectory(at: klasor, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            defer { try? fm.removeItem(at: klasor) }
            let yeni = klasor.appendingPathComponent("Gece Ufku.saver")
            guard calistir("/usr/bin/ditto", [kaynak.path, yeni.path]),
                  imzaGecerli(yeni, kimlik: saverKimlik, takim: takim) else { throw GuncellemeHatasi.paket }
            try degistir(hedef, yeni)
        } catch {
            Logger(subsystem: kimlik, category: "Guncelleyici").error("Ekran koruyucu yenilenemedi; eski paket korunuyor.")
        }
    }

    private static func calistir(_ yol: String, _ argumanlar: [String]) -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: yol)
        p.arguments = argumanlar
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        do { try p.run(); p.waitUntilExit(); return p.terminationStatus == 0 } catch { return false }
    }
}
