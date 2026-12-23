import CryptoKit
import Foundation

// Yalnız CI: özel anahtar 32 bayt ham Ed25519, base64 olarak korumalı ortam sırrından gelir.
// Açık anahtar uygulamanın Info.plist'ine derleme sırasında gömülür.
func bildirim(_ veri: Data, derleme: Int, anahtar: Curve25519.Signing.PrivateKey) throws -> GuncellemeBildirimi {
    let b = GuncellemeBildirimi(derleme: derleme, boyut: veri.count, sha256: GuncellemeBildirimi.ozet(veri), imza: "")
    let imza = try anahtar.signature(for: b.imzalanan).base64EncodedString()
    return GuncellemeBildirimi(derleme: derleme, boyut: veri.count, sha256: b.sha256, imza: imza)
}

func dene() throws {
    let veri = Data("deneme".utf8)
    let anahtar = Curve25519.Signing.PrivateKey()
    let b = try bildirim(veri, derleme: 29, anahtar: anahtar)
    let o = anahtar.publicKey
    precondition(b.dogrula(anahtar: o, mevcut: 28))
    precondition(!b.dogrula(anahtar: o, mevcut: 29))
    precondition(!b.dogrula(anahtar: Curve25519.Signing.PrivateKey().publicKey, mevcut: 28))
    precondition(!GuncellemeBildirimi(derleme: 30, boyut: b.boyut, sha256: b.sha256, imza: b.imza).dogrula(anahtar: o, mevcut: 28))
    precondition(!GuncellemeBildirimi(derleme: 29, boyut: b.boyut + 1, sha256: b.sha256, imza: b.imza).dogrula(anahtar: o, mevcut: 28))
    precondition(!GuncellemeBildirimi(derleme: 29, boyut: b.boyut, sha256: String(repeating: "0", count: 64), imza: b.imza).dogrula(anahtar: o, mevcut: 28))
    precondition(!GuncellemeBildirimi(derleme: 29, boyut: b.boyut, sha256: b.sha256, imza: "").dogrula(anahtar: o, mevcut: 28))
    precondition(GuncellemeBildirimi.ozet(Data("bozuk".utf8)) != b.sha256)
    print("İmzalı bildirim: 8/8")
}

if CommandLine.arguments == [CommandLine.arguments[0], "--self-test"] {
    try dene()
} else {
    let env = ProcessInfo.processInfo.environment
    guard CommandLine.arguments.count == 4, let derleme = Int(CommandLine.arguments[1]), derleme > 0,
          let metin = env["GECE_UFKU_UPDATE_PRIVATE_KEY"], let ham = Data(base64Encoded: metin),
          let acik = env["GECE_UFKU_UPDATE_PUBLIC_KEY"], let acikHam = Data(base64Encoded: acik) else {
        fatalError("Derleme/anahtar yapılandırması eksik")
    }
    let anahtar = try Curve25519.Signing.PrivateKey(rawRepresentation: ham)
    guard anahtar.publicKey.rawRepresentation == acikHam else { fatalError("Açık/özel anahtar eşleşmiyor") }
    let veri = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[2]), options: .mappedIfSafe)
    let b = try bildirim(veri, derleme: derleme, anahtar: anahtar)
    guard b.dogrula(anahtar: anahtar.publicKey, mevcut: derleme - 1), derleme > 1 else {
        fatalError("Bildirim doğrulanamadı")
    }
    let json = JSONEncoder()
    json.outputFormatting = [.sortedKeys]
    try json.encode(b).write(to: URL(fileURLWithPath: CommandLine.arguments[3]), options: .atomic)
}
