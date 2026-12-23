import Darwin
import Foundation

/// Aynı dosya sisteminde atomik yer değişimi; var olmayan hedef veya desteklenmeyen FS'de hata verir.
/// Çağıran taraf başarısızlıkta mevcut paketi yerinde, başarılıysa önceki paketi ikinci yolda tutar.
enum GuncellemeTakas {
    static func degistir(_ a: URL, _ b: URL) throws {
        let sonuc = a.path.withCString { ap in b.path.withCString { bp in renamex_np(ap, bp, UInt32(RENAME_SWAP)) } }
        if sonuc != 0 { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno)) }
    }
}
