// Dört sahneden (Şafak, Gün, Akşam, Gece) saate göre değişen macOS dinamik duvar kağıdı (.heic) üretir.
// Kullanım: swift DinamikDuvar/main.swift <png klasörü> <çıktı.heic>
import AVFoundation
import Foundation
import ImageIO

let args = CommandLine.arguments
guard args.count == 3 else { print("kullanım: main.swift <png-klasörü> <çıktı.heic>"); exit(1) }
let klasor = URL(fileURLWithPath: args[1]), cikti = URL(fileURLWithPath: args[2])
let sahneler = ["0-safak", "1-gun", "2-aksam", "3-gece"]
// Günün kesirli saatleri: 06:00 şafak, 12:00 gün, 18:00 akşam, 21:00 gece.
let zamanlar: [Double] = [0.25, 0.5, 0.75, 0.875]

let h24: [String: Any] = [
    "ti": zip(sahneler.indices, zamanlar).map { ["i": $0, "t": $1] as [String: Any] },
    "ap": ["l": 1, "d": 3],
]
let plist = try PropertyListSerialization.data(fromPropertyList: h24, format: .binary, options: 0)
let ns = "http://ns.apple.com/namespace/1.0/" as CFString
let meta = CGImageMetadataCreateMutable()
CGImageMetadataRegisterNamespaceForPrefix(meta, ns, "apple_desktop" as CFString, nil)
let etiket = CGImageMetadataTagCreate(ns, "apple_desktop" as CFString, "h24" as CFString, .string, plist.base64EncodedString() as CFString)!
CGImageMetadataSetTagWithPath(meta, nil, "apple_desktop:h24" as CFString, etiket)

guard let hedef = CGImageDestinationCreateWithURL(cikti as CFURL, AVFileType.heic as CFString, sahneler.count, nil) else {
    print("HEIC hedefi açılamadı"); exit(1)
}
for (i, ad) in sahneler.enumerated() {
    let url = klasor.appendingPathComponent(ad + ".png")
    guard let kaynak = CGImageSourceCreateWithURL(url as CFURL, nil),
          let resim = CGImageSourceCreateImageAtIndex(kaynak, 0, nil) else { print("okunamadı: \(url.path)"); exit(1) }
    let ayar = [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary
    if i == 0 { CGImageDestinationAddImageAndMetadata(hedef, resim, meta, ayar) }
    else { CGImageDestinationAddImage(hedef, resim, ayar) }
}
guard CGImageDestinationFinalize(hedef) else { print("yazılamadı"); exit(1) }
print("tamam: \(cikti.path)")
