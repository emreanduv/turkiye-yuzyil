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

## Millî ve dinî hassasiyet kuralları

Bu bölüm bütün oyun, uygulama, duvar kağıdı, saat yüzü ve tanıtım görsellerinde geçerlidir. Tema yazıyla söylenmez, hissettirilir; ama bir değere dokunduğu yerde o değerin kuralına uyar.

### Ay-yıldız ve bayrak
- **Resmî oranlar** (2893 sayılı Türk Bayrağı Kanunu ve Tüzüğü), dış çember yarıçapı R = bayrak eninin 1/4'ü: iç çember yarıçapı 0,8R ve merkezi uçum yönüne 0,25R kaymış; yıldızın çevrel çemberi yarıçapı 0,5R, merkezi dış çember merkezinden 1,2917R uzakta, **bir ucu hilale bakar**. Bütün üreticiler (`araclar/uret.py`, Wear OS, Swift `AyYildizOran`, `ortak/anduv-ortak.js`) bu oranlarla çizer; elle "yaklaşık" ay-yıldız çizilmez.
- **Renk:** bayrak kırmızısı `#E30A17`, ay-yıldız beyaz. Anma günlerinde kırmızı yerine sade gri.
- Ay-yıldız **ters, yan, kesik, yarım, eğri** çizilmez; üzerine yazı, logo, sayı ya da arayüz öğesi bindirilmez.
- Oyunlarda ay-yıldız ve bayrak **hedef, vurulan, kırılan, yanan, ezilen, yere düşen** bir nesne olmaz; zemin dokusu, halı, paspas, ayakkabı gibi ayak altı yüzeylerde kullanılmaz; satılan eşya, kozmetik ya da ganimet olmaz.
- Bayrak, markanın zemini ya da fonu olarak kullanılmaz (2893 sayılı Kanun). Bayrak gerekiyorsa tam ve resmî haliyle, gönderde ya da saygın bir yerde durur.

### Takvim: bayram, anma, saygı duruşu
- **Bayramlar** (23 Nisan, 19 Mayıs, 30 Ağustos, 28–29 Ekim): altın vurgu ve şerit, kutlama havası serbest.
- **Anma günleri** (12 Mart İstiklal Marşı'nın Kabulü, 18 Mart Çanakkale, 15 Temmuz Demokrasi ve Millî Birlik Günü, 10 Kasım): sade görünüm; kırmızı parıltı, konfeti, kutlama efekti, hareketli müzik yok; ay-yıldız gri.
- **10 Kasım 09:05:** saygı duruşu dakikası. Oyunlar sesi kısar ve bir dakika durur (`AnduvOrtak.saygiDurusu()`, Swift `Takvim1923.saygiDurusu()`); menü çubuğunda "☾ 09:05", ekran koruyucu durur.
- Günler resmî adlarıyla anılır; siyasi parti, siyasetçi görseli ya da yorum yok.

### Atatürk ve millî metinler
- Atatürk yalnız saygın ve resmî biçimde yer alır: karikatür, mizah, oyun karakteri, yapay zekâ ile değiştirilmiş görüntü ya da ses yok (5816 sayılı Kanun). Sözleri doğrulanmış kaynaktan, değiştirilmeden alınır.
- İstiklal Marşı süs ya da arka plan metni olarak, kısaltılarak veya değiştirilerek kullanılmaz.

### Dinî değerler
- Peygamberimiz, ehl-i beyt ve sahabe tasvir edilmez; Allah ve kutsal sayılan varlıklar beden olarak çizilmez; kutsal mekân ve eşya dövüşmez, kırılmaz, satılmaz (evren kuralı).
- **Ayet, hadis, besmele, Allah lafzı** duvar kağıdı, ekran koruyucu, ikon, zemin, kıyafet, oyun içi nesne gibi silinip atılabilecek, yere düşebilecek yerlerde süs olarak kullanılmaz. Bu metinler yalnız okumak için, Yaşam Rehberi'nde metin olarak yer alır.
- **Dinî günler** (Ramazan ve Kurban Bayramı ve arifeleri, kandiller, Kadir Gecesi, Ramazan ayı): yalnız yazı ve yumuşak ışık; müzik, konfeti, ödül, satış kampanyası ("kandil indirimi") bağlanmaz. Ezan sesi oyunlarda ses efekti olarak kullanılmaz.
- Hicrî tarihler Ümmü'l-Kurâ takvimiyle hesaplanır; Diyanet takvimiyle ±1 gün fark olabilir, bu yüzden kesin tarih iddiası yazılmaz.

### Aynı gün millî ve dinî gün (14 Aralık 2026)
Millî bir gün dinî bir güne denk gelirse (ör. 19 Mayıs 2027 = Kurban Bayramı'nın 4. günü) iki ad birlikte yazılır ve **daha kısıtlayıcı kural** (dinî gün: müzik, kampanya ve kutlama efekti yok) uygulanır.

### Kapsanan dinî günler
Diyanet takvimindeki bütün günler: Üç Ayların Başlangıcı, Regaib, Miraç, Berat, Ramazan başlangıcı, Kadir Gecesi, Ramazan ve Kurban bayramları (arifeleriyle), Hicri Yılbaşı, Aşure Günü, Mevlid. Diyanet'in yayımladığı yıllarda Diyanet tablosu, diğer yıllarda Ümmü'l-Kurâ hesabı kullanılır; tablo yayımlandıkça eklenir.

### İstiklal Marşı
Güftesi (Mehmet Akif Ersoy) kamu malıdır, değiştirilmeden ve tamamı/kıtası kaynaklı olarak yazılabilir. **Bestesi (Osman Zeki Üngör) kullanılmaz**: ne çalınır ne düzenlenir ne de fon müziği yapılır.

### Bayrak çiziminin dayanağı
Ay-yıldız Türk Bayrağı Tüzüğü m.4 ölçüleriyle çizilir: dış çember çapı G/2, iç çember çapı 2G/5 ve merkezi uçum yönüne G/16; yıldızın çevrel çemberi çapı G/4, bir ucu hilale bakar ve iç çemberin ekseni direk tarafında kestiği noktadan bu uca uzaklık G/3 (yıldız merkezi dış çember merkezinden 1.2833R). Tek kaynak `araclar/uret.py` ve Swift'te `AyYildizOran`.

### Marka mührü (karar: 14 Aralık 2026)
Ay-yıldız devlet amblemi niteliğinde olduğundan, onu içeren bir işaret marka olarak tescil edilemez (6769 sayılı SMK m.5/1-g ve ğ; Paris Sözleşmesi 6 mükerrer 2). Bu yüzden **marka mührü ve uygulama ikonları ay-yıldız taşımaz**: mühür, ufuk çizgisinden doğan kırmızı ışık ve altında 1923'tür. Işın çizilmez (ışınlı güneş siyasi bir amblemi çağrıştırabilir). Ay-yıldız yalnız bayram ve anma görünümlerinde, duvar kağıtlarında ve saat kadranında, resmî oranlarıyla yer alır. Tescile gitmeden önce bir marka vekiline danışılır.

### Ramazan: iftar ve sahur
Ramazan'da Mac menü çubuğu ve Apple Watch iftar/sahur sayacı gösterir. Vakitler Yaşam Rehberi ile aynı hesaptan gelir (adhan, "Turkey" yöntemi: imsak 18°, yatsı 17°, Diyanet temkinleri), resmî takvimle 1–2 dakika fark olabilir. Konum izni yalnız Ramazan'a bir gün kala ve Ramazan içinde istenir; izin yoksa İstanbul vakitleri kullanılır. Ramazan'ın başlangıcı ve bayram, Diyanet'in yayımladığı yıllarda Diyanet listesinden alınır.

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

### MrAnduvOS ile eşitleme (Emre, 20 Aralık 2026)
Gece Ufku ile MrAnduvOS'un ana teması tek tema gibi gelişir (Kaptan Mecit ↔ Champion Battle Manager gibi); birinde yapılan görsel iyileştirme öbürüne kendiliğinden geçer.
- **Gece Ufku çizimleri ve mühür** tek kaynak burasıdır; MrAnduvOS her derlemede alır (`mranduvos/tasarim/gece-ufku-esitle.sh`).
- **Manzaralar** tek kaynak MrAnduvOS'tur (`tasarim/duvar/foto`: Pardus 25 fotoğrafları, CC BY-SA, fotoğrafçılarıyla; `gercekci`: yapay zekâyla üretilmiş gerçekçi görseller). Buradaki Mac, Windows, Linux paketleri ve duvar kâğıdı arşivi onları derlemede çeker (`platformlar/araclar/manzaralar.sh`); `esitleme.yml` her gün bakar, yeni manzara varsa paketleri yeniden derletir. Kaynak ve atıf `KAYNAK-MANZARALAR.txt` ile her pakete girer.
- Varsayılan iki yanda aynı: Gece Ufku'yla başlar, duvar kâğıdı her dakika bir manzaraya geçer, kapatılabilir (Mac: menüde "Her dakika manzara"; Windows: Kişiselleştirme → Arka plan; Linux: `bash kur.sh --sabit`).
- Kopya elle güncellenmez; değişiklik önce tek kaynağına girer.

Tema paketi ücretsiz ve açık kaynak yayınlanır. Oyunlar ($1.99) yalnızca bu sistemin özgün çizimlerini kullanır.

## Ses ve dil

Kısa, net, saygılı. Fiille başlayan butonlar (“Maça başla”). Ünlem yok; tek ünlem markada: **Mr. Anduv!**
