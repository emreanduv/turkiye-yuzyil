import AppKit
import CryptoKit
import Darwin
import Foundation
import OSLog

/// İmzalı bildirim, ZIP'in sürümünü ve özetini önceden doğrular.
/// Anahtar yoksa (ör. ad-hoc geçiş sürümü) otomatik kurulum yapılmaz.
struct GuncellemeBildirimi: Codable {
    let derleme: Int
    let boyut: Int
    let sha256: String
    let imza: String

    var imzalanan: Data {
        Data("com.anduv.geceufku.menu\n\(derleme)\n\(boyut)\n\(sha256)\n".utf8)
    }

    func dogrula(anahtar: Curve25519.Signing.PublicKey, mevcut: Int) -> Bool {
        guard mevcut > 0, derleme > mevcut, boyut > 0, boyut <= 500 * 1024 * 1024,
              sha256.range(of: "^[0-9a-f]{64}$", options: .regularExpression) != nil,
              let veri = Data(base64Encoded: imza) else { return false }
        return anahtar.isValidSignature(veri, for: imzalanan)
    }

    static func ozet(_ veri: Data) -> String {
        SHA256.hash(data: veri).map { String(format: "%02x", $0) }.joined()
    }
}
