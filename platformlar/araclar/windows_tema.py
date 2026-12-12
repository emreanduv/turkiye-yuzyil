#!/usr/bin/env python3
"""Windows 10/11 için Mr. Anduv! 1923 .deskthemepack üretir (CAB arşivi: .theme + duvar kağıtları).
Kullanım: python3 platformlar/araclar/windows_tema.py   (repo kökünden; gerekli: pip install cabarchive, ImageMagick)"""
import os, subprocess, tempfile
from cabarchive import CabArchive, CabFile
KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PNG = os.path.join(KOK, "mr-anduv-1923", "png", "arkaplanlar")
DINAMIK = os.path.join(KOK, "mr-anduv-1923", "png", "macos-dinamik")
# (çıktı, başlık, mod, resimler [(kaynak png, ad)])
PAKETLER = [
    ("Mr-Anduv-1923-Gece-Ufku.deskthemepack", "Mr. Anduv! 1923 - Gece Ufku", "Dark",
     [(os.path.join(PNG, r + ".png"), r) for r in ["gece-ufku-masaustu-4k", "gece-ufku-macbook", "gece-ufku-masaustu-fhd"]]),
    ("Mr-Anduv-1923-Gun-Ufku.deskthemepack", "Mr. Anduv! 1923 - Gün Ufku (aydınlık)", "Light",
     [(os.path.join(DINAMIK, "1-gun.png"), "gun-ufku"), (os.path.join(DINAMIK, "0-safak.png"), "safak-ufku")]),
]
TEMA = r"""; Mr. Anduv! 1923 — Gece Ufku
[Theme]
DisplayName={baslik}

[Control Panel\Desktop]
Wallpaper=%ThemeDir%DesktopBackground\{ilk}.jpg
TileWallpaper=0
WallpaperStyle=10
Pattern=

[Slideshow]
Interval=1800000
Shuffle=0
ImagesRootPath=%ThemeDir%DesktopBackground
{ogeler}

[VisualStyles]
Path=%SystemRoot%\resources\themes\Aero\Aero.msstyles
ColorStyle=NormalColor
Size=NormalSize
ColorizationColor=0XC4E30613
AutoColorization=0
Transparency=1
SystemMode={mod}
AppMode={mod}

[Control Panel\Cursors]
DefaultValue=Windows Default

[Sounds]
SchemeName=@mmres.dll,-800

[MasterThemeSelector]
MTSM=RJSPBS
"""
for cikti, baslik, mod, resimler in PAKETLER:
    arc = CabArchive()
    with tempfile.TemporaryDirectory() as t:
        for kaynak, ad in resimler:
            j = os.path.join(t, ad + ".jpg")
            subprocess.run(["convert", kaynak, "-quality", "92", j], check=True)
            arc[f"DesktopBackground\\{ad}.jpg"] = CabFile(open(j, "rb").read())
    ogeler = "\n".join(f"Item{i}Path=%ThemeDir%DesktopBackground\\{ad}.jpg" for i, (_, ad) in enumerate(resimler))
    metin = TEMA.format(baslik=baslik, ilk=resimler[0][1], ogeler=ogeler, mod=mod)
    arc["Mr-Anduv-1923.theme"] = CabFile(metin.replace("\n", "\r\n").encode("utf-16"))
    yol = os.path.join(KOK, "platformlar", "windows", cikti)
    open(yol, "wb").write(arc.save(compress=True))
    print("tamam:", yol, os.path.getsize(yol) // 1024, "KB")
