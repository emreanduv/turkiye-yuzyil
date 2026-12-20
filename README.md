# Türkiye Yüzyılı — Mr. Anduv! 1923 tema paketi

**İndir / Download:** https://emreanduv.github.io/turkiye-yuzyil/ (Mac, Windows, Linux, Wear OS, duvar kağıtları)

MrAnduvOS'un ana temasıyla eşitlidir: Gece Ufku'yla başlar, duvar kâğıdı her dakika MrAnduvOS'un manzaralarından birine geçer (kapatılabilir). Manzaralar her gün MrAnduvOS'tan kendiliğinden gelir.

Pardus'un yüzyıl masaüstü temasının çatalı ve onun üzerine kurulan **Mr. Anduv! 1923** çoklu platform tema paketi: telefon, tablet, akıllı saat ve masaüstü için duvar kağıtları, saat yüzleri, komplikasyonlar, masaüstü temaları ve oyunlar için tasarım belirteçleri.

![Gece Ufku](mr-anduv-1923/png/arkaplanlar/gece-ufku-masaustu-fhd.png)

## İçindekiler

| Klasör | Ne var |
|---|---|
| `mr-anduv-1923/svg`, `png` | Gece Ufku duvar kağıtları (iPhone, Android, iPad, MacBook, 4K/FHD masaüstü, Apple Watch, Wear OS), logolar, saat kadranı taslakları, simgeler |
| `mr-anduv-1923/belirtecler` | Tek kaynaktan üretilen renk/ölçü dosyaları: CSS, JS, Swift, Kotlin, C# (Unity), GDScript (Godot), JSON |
| `mr-anduv-1923/bilesenler` | Web/Capacitor oyunları için hazır arayüz bileşenleri (Buton, Panel, Rozet, SkorKarti, SekmeCubugu, DilSecimi, Imza) |
| `platformlar/wear-os` | Wear OS saat yüzü "Gece Ufku 1923" (Watch Face Format, kod içermez) |
| `platformlar/apple-watch` | Apple Watch uygulaması + kadran komplikasyonları (WidgetKit) |
| `platformlar/windows` | Windows 10/11 teması (`.deskthemepack`) |
| `platformlar/macos` | macOS: gün boyu değişen dinamik duvar kağıdı, ekran koruyucu, menü çubuğu uygulaması, klasör ikonu (Releases › macos-paket) |
| `mr-anduv-1923/ortak` | Ortak modül: açılış mührü, dil sorusu, imza, bayram/kandil takvimi (tek JS + CSS dosyası) |
| `mr-anduv-1923/sablonlar` | Mağaza (App Store, Play), sosyal medya (LinkedIn, Instagram) ve ikon ailesi üreticisi; oyun repoları için tema senkronu iş akışı |
| `uygulamalar/merkez` | Mr. Anduv! Merkez: temalar, oyunlar ve saat yüzleri tek ekranda (ilk sürüm) |
| `images/mr-anduv-gece-ufku.png` | Pardus (GNOME/XFCE) paketine giren duvar kağıdı |
| kökteki diğer klasörler | Pardus'un özgün yüzyıl teması (ikonlar, duvar kağıdı, Debian paketi) |

## Kurulum

- **iPhone / iPad:** `png/arkaplanlar/gece-ufku-iphone.png` ya da `-ipad.png` dosyasını Fotoğraflar'a kaydet → Ayarlar › Duvar Kağıdı › Yeni Duvar Kağıdı Ekle.
- **Android:** `gece-ufku-android.png` → uzun bas › Duvar kağıdı ve stil. Material You renk paleti duvar kağıdından lacivert/kırmızıyı kendisi alır.
- **Apple Watch:** `gece-ufku-apple-watch.png` iPhone'da Fotoğraflar'a → Watch uygulaması › Kadran Galerisi › Fotoğraflar. Komplikasyonlar için `platformlar/apple-watch` uygulaması (TestFlight ile).
- **Wear OS:** Actions sekmesinde "Wear OS saat yüzü" çalıştırmasının çıktısındaki APK'yı saate `adb install` ile kur ya da Play Store'dan (yayınlandığında).
- **Windows:** `platformlar/windows/Mr-Anduv-1923-Gece-Ufku.deskthemepack` dosyasına çift tıkla. Koyu mod ve kırmızı vurgu rengiyle gelir.
- **macOS:** [platformlar/macos/README.md](platformlar/macos/README.md) — dinamik duvar kağıdı, ekran koruyucu, menü çubuğu uygulaması.
- **Pardus / Debian:** `make install` (ya da paketi derle); Gece Ufku, Arka Plan ayarlarında diğer yüzyıl duvar kağıtlarının yanında görünür.

## Oyunlarda kullanım

`mr-anduv-1923/belirtecler` altındaki dosyayı motora göre ekle (`Anduv1923.cs` Unity, `anduv_1923.gd` Godot, `mr-anduv-1923.js`/`.css` web/Capacitor, `Anduv1923.swift`, `Anduv1923.kt`). Kurallar ve renklerin kullanım notları: [TASARIM-SISTEMI.md](mr-anduv-1923/TASARIM-SISTEMI.md).

## Yeniden üretme

```bash
cd mr-anduv-1923 && python3 araclar/uret.py && python3 araclar/belirtec.py   # görseller + belirteçler
python3 platformlar/wear-os/araclar/kaynak_uret.py                           # saat yüzü kaynakları
python3 platformlar/araclar/windows_tema.py                                  # Windows teması
```

Gerekenler: Python 3, `rsvg-convert`, ImageMagick, `pip install cabarchive`, Barlow Condensed / Inter / JetBrains Mono yazı tipleri (Google Fonts, OFL).

## Pardus'a katkı

[PARDUS-KATKI.md](PARDUS-KATKI.md): Gece Ufku duvar kağıdını Pardus'un asıl reposuna önermek için adımlar ve PR metni.

## Lisans ve emek

Pardus yüzyıl teması: Fatih Altun, Yusuf Düzgün, Hugo Carvalho ve Pardus ekibi (GPL-3.0). Mr. Anduv! 1923 çizimleri sıfırdan, Mr. Anduv! için yapıldı ve bu repoda GPL-3.0 ile paylaşılıyor. Yazı tipleri SIL Open Font License.

Bir Mr. Anduv! yapımıdır. · 1923
