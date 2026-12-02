# Şablonlar

## Mağaza ve sosyal medya görselleri — `araclar/sablon.py`

```bash
python3 araclar/sablon.py magaza  --resim ekran.png --baslik "Maça başla" --alt "Kaptan Mecit" --ad kaptan-mecit --cikti cikti/
python3 araclar/sablon.py sosyal  --resim ekran.png --baslik "Yeni sürüm" --alt "Champion Battle Manager" --cikti cikti/
python3 araclar/sablon.py tanitim --baslik "Kervan Yolu" --alt "Rüzgâr türbini taşıyan tır simülasyonu" --resim ikon.png --cikti cikti/
python3 araclar/sablon.py ikon    --resim ikon-1024.png --cikti cikti/
```

| Tür | Çıktılar |
|---|---|
| `magaza` | App Store iPhone 6.9" 1290×2796 · iPad 13" 2064×2752 · Google Play telefon 1080×1920 |
| `sosyal` | LinkedIn 1200×1500 (her zaman ilk paylaşım) · Instagram 1080×1350 · Hikâye 1080×1920 |
| `tanitim` | Google Play tanıtım görseli 1024×500 |
| `ikon` | Aile çerçevesi: lacivert zemin, ince al çizgi, 1923 rozeti (1024×1024) |

Örnekler: `ornekler/` (Nutuk Salonu ve Yaşam Rehberi'nin gece modu ekranlarıyla).

İkon ailesi bir öneridir: mağazada tanınmış bir ikonu değiştirmeden önce bir oyunda dene.

## Tema senkronu — `tema-senkron.yml`

Bir oyun reposuna `.github/workflows/tema-senkron.yml` olarak kopyala. Her pazartesi ortak modülü ve renk belirteçlerini bu repodan çeker; değişiklik varsa `tema-senkron` dalında PR açar. `main`'e doğrudan yazmaz.
