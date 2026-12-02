#!/usr/bin/env python3
"""Windows 10/11 için Mr. Anduv! 1923 .deskthemepack üretir (CAB arşivi: .theme + duvar kağıtları).
Kullanım: python3 platformlar/araclar/windows_tema.py   (repo kökünden; gerekli: pip install cabarchive, ImageMagick)"""
import os, subprocess, tempfile
from cabarchive import CabArchive, CabFile
KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PNG = os.path.join(KOK, "mr-anduv-1923", "png", "arkaplanlar")
CIKTI = os.path.join(KOK, "platformlar", "windows", "Mr-Anduv-1923-Gece-Ufku.deskthemepack")
RESIMLER = ["gece-ufku-masaustu-4k", "gece-ufku-macbook", "gece-ufku-masaustu-fhd"]
TEMA = r"""; Mr. Anduv! 1923 — Gece Ufku
[Theme]
DisplayName=Mr. Anduv! 1923 - Gece Ufku

[Control Panel\Desktop]
Wallpaper=%ThemeDir%DesktopBackground\gece-ufku-masaustu-4k.jpg
TileWallpaper=0
WallpaperStyle=10
Pattern=

[Slideshow]
Interval=1800000
Shuffle=0
ImagesRootPath=%ThemeDir%DesktopBackground
Item0Path=%ThemeDir%DesktopBackground\gece-ufku-masaustu-4k.jpg
Item1Path=%ThemeDir%DesktopBackground\gece-ufku-macbook.jpg
Item2Path=%ThemeDir%DesktopBackground\gece-ufku-masaustu-fhd.jpg

[VisualStyles]
Path=%SystemRoot%\resources\themes\Aero\Aero.msstyles
ColorStyle=NormalColor
Size=NormalSize
ColorizationColor=0XC4E30613
AutoColorization=0
Transparency=1
SystemMode=Dark
AppMode=Dark

[Control Panel\Cursors]
DefaultValue=Windows Default

[Sounds]
SchemeName=@mmres.dll,-800

[MasterThemeSelector]
MTSM=RJSPBS
"""
arc = CabArchive()
with tempfile.TemporaryDirectory() as t:
    for r in RESIMLER:
        j = os.path.join(t, r + ".jpg")
        subprocess.run(["convert", os.path.join(PNG, r + ".png"), "-quality", "92", j], check=True)
        arc[f"DesktopBackground\\{r}.jpg"] = CabFile(open(j, "rb").read())
arc["Mr-Anduv-1923.theme"] = CabFile(TEMA.replace("\n", "\r\n").encode("utf-16"))
open(CIKTI, "wb").write(arc.save(compress=True))
print("tamam:", CIKTI, os.path.getsize(CIKTI) // 1024, "KB")
