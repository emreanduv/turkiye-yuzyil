# Mr. Anduv! 1923 — tasarım sistemi

Mr. Anduv! oyun ve uygulamalarının, telefon/tablet/saat/masaüstü tema paketinin ortak görsel dili. Çıkış noktası Pardus'un yüzyıl teması (gece laciverti, bayrak kırmızısı, bordo gölge, gök mavisi ikonlar, çapraz ışık çizgileri); bu sistemdeki bütün çizimler sıfırdan, Mr. Anduv! için yapıldı. Pardus'un dosyaları GPL-3.0 lisanslı olduğu için ücretli oyunlara doğrudan kopyalanmaz, yalnızca ilham kaynağıdır.

Hava: **gece, ışık, ciddiyet.** Koyu lacivert zemin üzerinde az ama keskin kırmızı; altın yalnızca 1923 imzasında ve ödülde parlar. Tema hissettirilir, yazılmaz: slogan, kurum logosu ya da tema kelimesi uygulama içinde metin olarak geçmez.

## Değişmez kurallar

1. **Açılış:** ilk ekran her zaman `DilSecimi`; dil sorusu atlanmaz.
2. **İlk sekme serbest moddur** (hazırlık maçı, serbest sürüş), ikinci sekme kariyer/bölümler. `SekmeCubugu` kaydırma konumunu korur, menü başa zıplamaz.
3. **Ana ekranda `Imza`:** “Bir Mr. Anduv! yapımıdır.” + 1923.
4. **Düzen FM2010 menajer modu çizgisidir** (Fırsat, Borsa, Futbol Akışı ekranları). Bu sistem o düzeni değiştirmez; `Panel` başlık bandı, renk ve detay katar.
5. **Reklam panoları ve stadyum tabelaları** yalnızca Mr. Anduv! markasını, oyunlarını ve sosyal hesaplarını gösterir.
6. **Görsel kalite tabanı:** ilk sürümden itibaren ışık, parıltı, katmanlı arka plan; kaba yer tutucu çizim yok.

## Renk

İki tema: **Gece** (varsayılan, birincil) ve **Gün**.

- Kimlik renkleri: `lacivert` (büyük alanlar, kadran zemini), `al` (birincil eylem, canlı, aktif sekme çizgisi), `bordo` (özel başlık bantları), `altin` (yıldız, 1923, kupa).
- Arayüz: `zemin` → `panel` → `panel-ust` katmanları; ayırıcı `cizgi`.
- Metin: `murekkep` ana metin, `murekkep-soluk` ikincil. Kırmızı metin gerekirse `al-metin` kullan, `al` değil (gece temasında okunurluk için açıldı). Al/bordo dolgu üstünde `al-ustu`; altın ve gök dolgu üstünde `lacivert-metin`.
- `gok` bağlantı, seçim ve odak halkası rengidir.
- Galibiyet/yükseliş `yesil`, yenilgi/düşüş `al-metin`; ikisinin açıklıkları farklıdır ama yine de ▲/▼ işareti eklenir.
- Kırmızı ekranın en fazla onda biri kadar yer kaplar; parıltı (`parilti-al`) yalnızca canlı maç, gol anı ve birincil butonda.

Tüm metin çiftleri iki temada da en az 4.5:1 kontrastlıdır; değerler `tokens.json` notlarında.

## Yazı

- **Gösteri — Barlow Condensed** (Google Fonts): başlıklar, oyun adları, takım adları, saat kadranındaki saat. Sıkı ve sportif, FM başlık bantlarına oturur.
- **Gövde — Inter:** metin, tablolar, etiketler. Etiketler büyük harf ve harf aralıklı (`etiket`).
- **Skor — JetBrains Mono:** skor, saat, para ve istatistik; eşit genişlikli rakamlar değer değiştikçe titremez.

Üç yazı da açık lisanslı ve ücretsizdir, Türkçe ve Türk dillerinin harflerini (ğ, ş, ı, İ, ə, ү, қ) destekler.

## Boşluk ve köşe

4px tabanlı: `bosluk-1` 4 · `bosluk-2` 8 · `bosluk-3` 12 · `bosluk-4` 16 · `bosluk-6` 24 · `bosluk-8` 32. Köşeler: `kose-k` 4 (rozet), `kose-o` 8 (buton, panel), `kose-b` 16 (widget, saat komplikasyonu, skor kartı).

## Motifler

- **Hilal ve yıldız**, bayrak oranlarına yakın, al dolgu ve yumuşak kırmızı parıltıyla; çevresinde ince yörünge halkaları ve tek bir gök mavisi yay.
- **Çapraz ışık çizgileri:** sağ üste doğru, beyaz, %4–16 opaklık. Kaynak temadan gelen hareket hissi.
- **Köşe parıltısı:** sağ altta al/bordo radyal ışık.
- **1923:** gösteri yazısıyla, altın renkte ya da duvar kağıtlarında %7 opaklıkla dev boyutta.

## Simgeler

24px çizgi simgeler, 1.75 çizgi kalınlığı, yuvarlak uçlar, `gok` mürekkep (`assets/Simgeler`). Yeni simge aynı ızgarada çizilir.

## Platform paketi

| Platform | Ne yapılabilir | Bu sistemde |
|---|---|---|
| Wear OS | Gerçek saat yüzü (Watch Face Format) | `Saat/kadran-analog-wearos` |
| Apple Watch | Saat yüzü yapılamaz; komplikasyon, widget ve Fotoğraflar kadranı | `Saat/kadran-dijital-apple-watch` (komplikasyon dili), `Arkaplanlar/gece-ufku-saat` |
| iPhone / iPad | Duvar kağıdı, widget, koyu/renkli ikon | `Arkaplanlar/gece-ufku-telefon`, `SkorKarti` widget dili |
| Android | Duvar kağıdı, ikon paketi, Material You rengi | aynı + `Simgeler` |
| macOS / Windows / Linux | Duvar kağıdı, vurgu rengi; Windows `.deskthemepack`; Pardus GTK teması | `Arkaplanlar/gece-ufku-masaustu` |

Tema paketi ücretsiz ve açık kaynak yayınlanır. Oyunlar ($1.99) yalnızca bu sistemin özgün çizimlerini kullanır.

## Ses ve dil

Kısa, net, saygılı. Fiille başlayan butonlar (“Maça başla”). Ünlem yok; tek ünlem markada: **Mr. Anduv!**
