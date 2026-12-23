# Gece Ufku — macOS paketi

İndirme: repodaki **Releases › macos-paket** sayfası (her güncellemede otomatik yenilenir).

| Dosya | Ne yapar | Kurulum |
|---|---|---|
| `Gece-Ufku-Dinamik.heic` | Gün boyu değişen duvar kâğıdı: 06:00 Şafak, 12:00 Gün, 18:00 Akşam, 21:00 Gece. Açık/koyu görünüme de uyar. | Sistem Ayarları › Duvar Kâğıdı › **Fotoğraf Ekle** › dosyayı seç › "Dinamik" |
| `Gece-Ufku.saver.zip` | Ekran koruyucu: akan ışık çizgileri, nefes alan hilal parıltısı, saat ve imza | Zip'i aç, `Gece Ufku.saver`'a çift tıkla › Yükle |
| `Gece-Ufku-Menu.app.zip` | Menü çubuğunda ☾ 29 Ekim geri sayımı; tek tıkla duvar kâğıdını uygular, seçtiğin klasörleri Gece Ufku ikonuna boyar | Zip'i aç, Uygulamalar'a sürükle |
| `klasor-gece-ufku.png` | Klasör ikonu | Görüntüyü aç, ⌘C › klasörde ⌘I › sol üstteki ikona tıkla › ⌘V |

**Görünüm:** Menüde **Aydınlık / Otomatik / Koyu** seçimi var. Otomatik, macOS'un gün doğumu ve batımına göre geçişidir; dinamik duvar kâğıdı da gündüz Gün, gece Gece sahnesine geçer.

**İlk açılış uyarısı:** Uygulama ve ekran koruyucu henüz Apple Developer ID ile imzalı değil (ad-hoc). macOS "doğrulanamadı" derse: Sistem Ayarları › Gizlilik ve Güvenlik › **Yine de Aç**. Kalıcı çözüm: Developer ID sertifikası repoya gizli değişken olarak eklenince iş akışı imzalayıp Apple'a onaylatır (notarization).

Vurgu rengi için: Sistem Ayarları › Görünüm › Koyu, Vurgu rengi › Kırmızı.

Yeniden üretme: sahneler `mr-anduv-1923/araclar/uret.py` ile, `.heic` ve uygulamalar `.github/workflows/macos.yml` ile (macOS gerekir).

## Otomatik güncellemenin güvenli geçişi (denetim önerisi)

- Derleme 28 ad-hoc imzalıdır; eski `surum.txt` protokolüne güvenilmez. Bu değişiklik **bir kez doğrulanmış kurulum** gerektirir. Yeni protokol eski imzasız göstergeyi yayımlamaz; eski kurucu betiği (`mranduv-studio`) da bu nedenle önce güncellenmelidir. Elle kurulum için sabit ZIP adı korunur.
- `GECE_UFKU_UPDATE_PUBLIC_KEY` repo değişkeni (ham 32 bayt Ed25519 açık anahtarı, base64); `GECE_UFKU_UPDATE_PRIVATE_KEY` korumalı yayın ortamı sırrı (karşılık gelen ham 32 bayt Ed25519 özel anahtarı, base64). Açık anahtar paket Info.plist'ine gömülür, özel anahtar koda/artefakta alınmaz. Mevcut Developer ID / notarization sırları da gerekir. Anahtarlar yoksa **sessiz otomatik kurulum yoktur**. Anahtar rotasyonu ayrı, imzalı geçiş olarak tasarlanmalıdır.
- Standart kullanıcılar için kullanıcının yazabildiği `~/Applications` tercih edilir. Sistem uygulamalarına zorla yazılmaz, karantina kaldırılmaz.
- ZIP sürüm adına bağlıdır; imzalı JSON (derleme, uzunluk, SHA-256) yayımlanır. İmza ve ZIP özeti çıkarılmadan önce, Developer ID ve Gatekeeper çıkarıldıktan sonra doğrulanır.
- App aynı disk üzerinde atomik değiştirilir; başlangıç başarısızsa geri takas denenir. Başlatma, uygulama sağlığı kanıtı değildir. Önceki paket yazılabilir uygulama ebeveynindeki gizli `.GeceUfku-guncelle-*` klasöründe saklanır (Finder'da Cmd+Shift+. ile görünür). Yeni sürümün gerçekten çalıştığı doğrulandıktan sonra kullanıcı/operatör eski kopyaları temizleyebilir. Otomatik sağlık onayı ve güvenli yedek temizliği sonraki iştir.
- Birleştirmeden önce macOS 14/15/26'da gerçek paket, standart kullanıcı, yarıda kesilme, başka yayıncı, bozuk ZIP, Gatekeeper, relaunch ve ekran koruyucu senaryoları doğrulanmalıdır. Uzun vadede Sparkle 2 gibi olgun bir updater tercih edilir.
