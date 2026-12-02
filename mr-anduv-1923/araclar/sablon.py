#!/usr/bin/env python3
"""Mr. Anduv! 1923 mağaza ve sosyal medya şablon üreticisi.

Ekran görüntülerini Gece Ufku çerçevesine yerleştirir, ikonları aile çerçevesine alır.
  python3 araclar/sablon.py magaza  --resim ekran.png --baslik "Maça başla" [--alt "Kaptan Mecit"] --cikti klasor/
  python3 araclar/sablon.py sosyal  --resim ekran.png --baslik "Yeni sürüm" --alt "Champion Battle Manager" --cikti klasor/
  python3 araclar/sablon.py tanitim --baslik "Kaptan Mecit" --alt "Tecmo ruhunda futbol" [--resim ikon.png] --cikti klasor/
  python3 araclar/sablon.py ikon    --resim ikon.png --cikti klasor/
Çıktılar: App Store iPhone 6.9" (1290×2796), iPad 13" (2064×2752), Google Play ekran (1080×1920),
Play tanıtım görseli (1024×500), LinkedIn (1200×1500), Instagram (1080×1350), Hikâye (1080×1920), ikon (1024×1024).
Gerekenler: rsvg-convert; yazı tipleri Barlow Condensed ve Inter.
"""
import argparse, base64, html, os, subprocess, tempfile
KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARKA = os.path.join(KOK, "png", "arkaplanlar")
MUHUR = os.path.join(KOK, "svg", "logolar", "mr-anduv-1923-muhur.svg")

def uri(yol):
    tip = "image/svg+xml" if yol.endswith(".svg") else "image/png" if yol.endswith(".png") else "image/jpeg"
    return f"data:{tip};base64," + base64.b64encode(open(yol, "rb").read()).decode()

def boyut(yol):
    o = subprocess.run(["identify", "-format", "%w %h", yol], capture_output=True, text=True, check=True).stdout.split()
    return int(o[0]), int(o[1])

def arka(w, h):
    r = w / h
    ad = "gece-ufku-iphone" if r < 0.8 else "gece-ufku-masaustu-4k" if r > 1.2 else "gece-ufku-ipad"
    return uri(os.path.join(ARKA, ad + ".png"))

def yaz(svg, cikti):
    with tempfile.NamedTemporaryFile("w", suffix=".svg", delete=False) as f:
        f.write(svg); yol = f.name
    subprocess.run(["rsvg-convert", yol, "-o", cikti], check=True); os.unlink(yol)
    print("→", cikti)

def metin(x, y, s, boy, renk="#F2F4F8", aile="Barlow Condensed", agirlik=700, hiza="middle", aralik=0):
    return (f'<text x="{x}" y="{y}" text-anchor="{hiza}" font-family="{aile}, Arial Narrow, sans-serif" font-weight="{agirlik}" '
            f'font-size="{boy}" fill="{renk}" letter-spacing="{aralik}">{html.escape(s)}</text>')

def imza(w, y, boy):
    return (f'<text x="{w/2}" y="{y}" text-anchor="middle" font-family="Inter, sans-serif" font-weight="600" font-size="{boy}" fill="#A9B3CC" letter-spacing="{boy*0.06:.1f}">'
            f'Bir Mr. Anduv<tspan fill="#FF6B6B">!</tspan> yapımıdır.  <tspan fill="#FFCC00" font-family="Barlow Condensed" font-weight="700" letter-spacing="{boy*0.2:.1f}">1923</tspan></text>')

def cerceve(w, h, resim, baslik, alt, ust_oran=0.20):
    """Üstte başlık, ortada yuvarlak köşeli ekran görüntüsü (gölgeli), altta imza."""
    iw, ih = boyut(resim)
    ust = h * ust_oran; alt_bosluk = h * 0.07
    maxw, maxh = w * 0.84, h - ust - alt_bosluk - h * 0.03
    k = min(maxw / iw, maxh / ih); rw, rh = iw * k, ih * k
    x, y = (w - rw) / 2, ust + (maxh - rh) / 2
    rad = rw * 0.06
    bb = min(w * 0.105, h * 0.052)
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 {w} {h}" width="{w}" height="{h}">
<defs><clipPath id="k"><rect x="{x:.1f}" y="{y:.1f}" width="{rw:.1f}" height="{rh:.1f}" rx="{rad:.1f}"/></clipPath>
<filter id="g" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="{h*0.008:.1f}" stdDeviation="{h*0.012:.1f}" flood-color="#000" flood-opacity=".55"/></filter>
<filter id="p" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="{w*0.03:.1f}"/></filter></defs>
<image href="{arka(w, h)}" x="0" y="0" width="{w}" height="{h}" preserveAspectRatio="xMidYMid slice"/>
<rect x="{x:.1f}" y="{y:.1f}" width="{rw:.1f}" height="{rh:.1f}" rx="{rad:.1f}" fill="#E30613" opacity=".35" filter="url(#p)"/>
<rect x="{x:.1f}" y="{y:.1f}" width="{rw:.1f}" height="{rh:.1f}" rx="{rad:.1f}" fill="#0E1428" filter="url(#g)"/>
<image href="{uri(resim)}" x="{x:.1f}" y="{y:.1f}" width="{rw:.1f}" height="{rh:.1f}" clip-path="url(#k)" preserveAspectRatio="xMidYMid slice"/>
<rect x="{x:.1f}" y="{y:.1f}" width="{rw:.1f}" height="{rh:.1f}" rx="{rad:.1f}" fill="none" stroke="#2E3F72" stroke-width="{w*0.004:.1f}"/>
{metin(w/2, ust*0.52, baslik, bb)}
{metin(w/2, ust*0.52 + bb*0.75, alt or "", bb*0.36, "#27AFD9", "Inter", 600, aralik=bb*0.02) if alt else ""}
{imza(w, h - alt_bosluk*0.42, w*0.026)}
</svg>'''
    return svg

def tanitim(w, h, baslik, alt, resim=None):
    m = h * 0.56
    sol = f'<image href="{uri(resim) if resim else uri(MUHUR)}" x="{h*0.2}" y="{(h-m)/2}" width="{m}" height="{m}"/>'
    tx = h * 0.2 + m + h * 0.12
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">
<image href="{arka(w, h)}" x="0" y="0" width="{w}" height="{h}" preserveAspectRatio="xMidYMid slice"/>
<defs><linearGradient id="kar" x1="0" x2="1"><stop offset="0" stop-color="#0E1428" stop-opacity=".25"/><stop offset=".45" stop-color="#0E1428" stop-opacity=".7"/><stop offset="1" stop-color="#0E1428" stop-opacity=".8"/></linearGradient></defs>
<rect width="{w}" height="{h}" fill="url(#kar)"/>
{sol}
{metin(tx, h*0.52, baslik, h*0.17, hiza="start")}
{metin(tx, h*0.52 + h*0.11, alt or "", h*0.062, "#27AFD9", "Inter", 600, "start")}
{metin(tx, h*0.52 + h*0.22, "Bir Mr. Anduv! yapımıdır. · 1923", h*0.042, "#A9B3CC", "Inter", 600, "start")}
</svg>'''

def ikon(resim):
    w = 1024; ic = w * 0.84; o = (w - ic) / 2
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {w}" width="{w}" height="{w}">
<defs><radialGradient id="a" cx=".3" cy=".25" r=".9"><stop offset="0" stop-color="#2E3F72"/><stop offset=".6" stop-color="#1E2A4F"/><stop offset="1" stop-color="#0E1428"/></radialGradient>
<clipPath id="c"><rect x="{o}" y="{o}" width="{ic}" height="{ic}" rx="{ic*0.18}"/></clipPath></defs>
<rect width="{w}" height="{w}" fill="url(#a)"/>
<image href="{uri(resim)}" x="{o}" y="{o}" width="{ic}" height="{ic}" clip-path="url(#c)" preserveAspectRatio="xMidYMid slice"/>
<rect x="{o}" y="{o}" width="{ic}" height="{ic}" rx="{ic*0.18}" fill="none" stroke="#E30613" stroke-opacity=".85" stroke-width="5"/>
<rect x="{w-o-200}" y="{w-o-58}" width="200" height="62" rx="31" fill="#0E1428" stroke="#2E3F72" stroke-width="3"/>
<text x="{w-o-100}" y="{w-o-12}" text-anchor="middle" font-family="Barlow Condensed" font-weight="700" font-size="46" letter-spacing="8" fill="#FFCC00">1923</text>
</svg>'''

def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("tur", choices=["magaza", "sosyal", "tanitim", "ikon"])
    a.add_argument("--resim"); a.add_argument("--baslik", default=""); a.add_argument("--alt", default="")
    a.add_argument("--cikti", default="."); a.add_argument("--ad", default="")
    g = a.parse_args(); os.makedirs(g.cikti, exist_ok=True)
    on = (g.ad + "-") if g.ad else ""
    if g.tur == "magaza":
        for ad, (w, h) in {"appstore-iphone-6.9": (1290, 2796), "appstore-ipad-13": (2064, 2752), "play-telefon": (1080, 1920)}.items():
            yaz(cerceve(w, h, g.resim, g.baslik, g.alt), os.path.join(g.cikti, f"{on}{ad}.png"))
    elif g.tur == "sosyal":
        for ad, (w, h) in {"linkedin": (1200, 1500), "instagram": (1080, 1350), "hikaye": (1080, 1920)}.items():
            yaz(cerceve(w, h, g.resim, g.baslik, g.alt, 0.22), os.path.join(g.cikti, f"{on}{ad}.png"))
    elif g.tur == "tanitim":
        yaz(tanitim(1024, 500, g.baslik, g.alt, g.resim), os.path.join(g.cikti, f"{on}play-tanitim-1024x500.png"))
    else:
        yaz(ikon(g.resim), os.path.join(g.cikti, f"{on}ikon-1024.png"))

if __name__ == "__main__":
    main()
