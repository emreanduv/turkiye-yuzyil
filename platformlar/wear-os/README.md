# Gece Ufku 1923 — Wear OS saat yüzü

İndirme: **Releases › wear-os-paket** › `Gece-Ufku-1923-WearOS.apk` (Wear OS 4 ve sonrası: Pixel Watch, Galaxy Watch 4 ve sonrası, yeni nesil saatler).

## Kurulum (bilgisayarsız, telefondan)
1. Saatte: Ayarlar › Sistem › Hakkında › **Yapı numarası**'na 7 kez dokun (Geliştirici seçenekleri açılır).
2. Saatte: Ayarlar › Geliştirici seçenekleri › **ADB hata ayıklama** ve **Kablosuz hata ayıklama**'yı aç; saat ile telefon aynı Wi-Fi'de olsun.
3. Telefona Play Store'dan **Bugjaeger** ya da **Wear Installer 2** uygulamasını kur, APK'yı telefona indir.
4. Uygulamada saatin IP adresini gir (Kablosuz hata ayıklama ekranında yazar), saatte çıkan izni onayla, APK'yı seç › Yükle.
5. Saatte kadrana uzun bas › sağa kaydır › **+** › **Gece Ufku 1923**. Kadrana uzun basıp **Düzenle** ile üç yuvaya istediğin bilgiyi koyabilirsin.

## Kurulum (bilgisayardan)
`adb connect <saat-ip>:<port>` ve `adb install Gece-Ufku-1923-WearOS.apk`

Play Store sürümü: imza anahtarı gizli değişkenleri (ANDROID_KEYSTORE_B64, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD) eklenince iş akışı imzalı AAB üretir; Play Console'a yükleme son adımı Emre'nin.
