# Gece Ufku — macOS paketi

İndirme: repodaki **Releases › macos-paket** sayfası (her güncellemede otomatik yenilenir).

| Dosya | Ne yapar | Kurulum |
|---|---|---|
| `Gece-Ufku-Dinamik.heic` | Gün boyu değişen duvar kağıdı: 06:00 Şafak, 12:00 Gün, 18:00 Akşam, 21:00 Gece. Açık/koyu görünüme de uyar. | Sistem Ayarları › Duvar Kağıdı › **Fotoğraf Ekle** › dosyayı seç › "Dinamik" |
| `Gece-Ufku.saver.zip` | Ekran koruyucu: akan ışık çizgileri, nefes alan hilal parıltısı, saat ve imza | Zip'i aç, `Gece Ufku.saver`'a çift tıkla › Yükle |
| `Gece-Ufku-Menu.app.zip` | Menü çubuğunda ☾ 29 Ekim geri sayımı; tek tıkla duvar kağıdını uygular, seçtiğin klasörleri Gece Ufku ikonuna boyar | Zip'i aç, Uygulamalar'a sürükle |
| `klasor-gece-ufku.png` | Klasör ikonu | Görüntüyü aç, ⌘C › klasörde ⌘I › sol üstteki ikona tıkla › ⌘V |

**Görünüm:** Menüde **Aydınlık / Otomatik / Koyu** seçimi var. Otomatik, macOS'un gün doğumu ve batımına göre geçişidir; dinamik duvar kağıdı da gündüz Gün, gece Gece sahnesine geçer.

**İlk açılış uyarısı:** Uygulama ve ekran koruyucu henüz Apple Developer ID ile imzalı değil (ad-hoc). macOS "doğrulanamadı" derse: Sistem Ayarları › Gizlilik ve Güvenlik › **Yine de Aç**. Kalıcı çözüm: Developer ID sertifikası repoya gizli değişken olarak eklenince iş akışı imzalayıp Apple'a onaylatır (notarization).

Vurgu rengi için: Sistem Ayarları › Görünüm › Koyu, Vurgu rengi › Kırmızı.

Yeniden üretme: sahneler `mr-anduv-1923/araclar/uret.py` ile, `.heic` ve uygulamalar `.github/workflows/macos.yml` ile (macOS gerekir).
