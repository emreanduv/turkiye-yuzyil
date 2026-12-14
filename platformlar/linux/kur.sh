#!/usr/bin/env bash
# Gece Ufku 1923 — Linux (GNOME, XFCE, Cinnamon, MATE, KDE Plasma) tek komutla kurulum.
# Kullanım: bash kur.sh            (koyu, Gece Ufku)
#           bash kur.sh --aydinlik  (aydınlık görünüm)
#           bash kur.sh --kaldir    (önceki duvar kağıdına döner)
# Yönetici yetkisi istemez; yalnız kendi kullanıcının ayarlarını değiştirir.
set -euo pipefail
BURASI="$(cd "$(dirname "$0")" && pwd)"
HEDEF="${XDG_DATA_HOME:-$HOME/.local/share}/backgrounds/gece-ufku"
YEDEK="$HEDEF/onceki-ayarlar"
mkdir -p "$HEDEF"

kip="koyu"
case "${1:-}" in --aydinlik) kip="aydinlik";; --kaldir) kip="kaldir";; esac

if [ "$kip" = "kaldir" ]; then
  if [ -f "$YEDEK" ]; then
    # shellcheck disable=SC1090
    . "$YEDEK"
    command -v gsettings >/dev/null && [ -n "${ONCEKI_GNOME:-}" ] && gsettings set org.gnome.desktop.background picture-uri "$ONCEKI_GNOME" || true
    command -v gsettings >/dev/null && [ -n "${ONCEKI_GNOME_KOYU:-}" ] && gsettings set org.gnome.desktop.background picture-uri-dark "$ONCEKI_GNOME_KOYU" || true
    echo "Önceki duvar kağıdına dönüldü."
  else
    echo "Kaydedilmiş önceki ayar yok."
  fi
  exit 0
fi

cp -f "$BURASI"/duvar/*.png "$HEDEF"/
RESIM="$HEDEF/gece-ufku-masaustu-4k.png"
masaustu="${XDG_CURRENT_DESKTOP:-}${DESKTOP_SESSION:-}"
masaustu="${masaustu,,}"
uygulandi=""

if command -v gsettings >/dev/null 2>&1 && gsettings list-schemas | grep -qx org.gnome.desktop.background; then
  [ -f "$YEDEK" ] || {
    echo "ONCEKI_GNOME='$(gsettings get org.gnome.desktop.background picture-uri | tr -d "'")'" > "$YEDEK"
    echo "ONCEKI_GNOME_KOYU='$(gsettings get org.gnome.desktop.background picture-uri-dark 2>/dev/null | tr -d "'")'" >> "$YEDEK"
  }
  gsettings set org.gnome.desktop.background picture-uri "file://$RESIM"
  gsettings set org.gnome.desktop.background picture-uri-dark "file://$RESIM" 2>/dev/null || true
  gsettings set org.gnome.desktop.background picture-options zoom
  if [ "$kip" = "koyu" ]; then
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true
  else
    gsettings set org.gnome.desktop.interface color-scheme default 2>/dev/null || true
  fi
  # GNOME 47+: kırmızı vurgu rengi
  gsettings set org.gnome.desktop.interface accent-color red 2>/dev/null || true
  # Cinnamon ve MATE
  gsettings set org.cinnamon.desktop.background picture-uri "file://$RESIM" 2>/dev/null || true
  gsettings set org.mate.background picture-filename "$RESIM" 2>/dev/null || true
  uygulandi="GNOME"
fi

if command -v xfconf-query >/dev/null 2>&1 && [[ "$masaustu" == *xfce* ]]; then
  for ozellik in $(xfconf-query -c xfce4-desktop -l | grep -E 'last-image$'); do
    xfconf-query -c xfce4-desktop -p "$ozellik" -s "$RESIM"
  done
  if [ "$kip" = "koyu" ]; then
    xfconf-query -c xsettings -p /Net/ThemeName -s "Adwaita-dark" 2>/dev/null || true
  fi
  uygulandi="XFCE"
fi

if command -v plasma-apply-wallpaperimage >/dev/null 2>&1; then
  plasma-apply-wallpaperimage "$RESIM" >/dev/null
  if [ "$kip" = "koyu" ]; then plasma-apply-colorscheme BreezeDark >/dev/null 2>&1 || true
  else plasma-apply-colorscheme BreezeLight >/dev/null 2>&1 || true; fi
  uygulandi="KDE Plasma"
fi

if [ -n "$uygulandi" ]; then
  echo "Gece Ufku uygulandı ($uygulandi, $kip). Geri almak için: bash kur.sh --kaldir"
else
  echo "Masaüstü tanınmadı. Duvar kağıtları burada: $HEDEF"
fi
