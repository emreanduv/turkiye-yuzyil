#!/usr/bin/env bash
# Gece Ufku 1923 — Linux (GNOME, XFCE, Cinnamon, MATE, KDE Plasma) tek komutla kurulum.
# Kullanım: bash kur.sh            (koyu, Gece Ufku)
#           bash kur.sh --aydinlik  (aydınlık görünüm)
#           bash kur.sh --sabit     (yalnız Gece Ufku; manzara gösterisi olmadan)
#           bash kur.sh --kaldir    (kurulumdan önceki bütün ayarlara döner)
# Varsayılan, MrAnduvOS'taki gibi: Gece Ufku'yla başlar, duvar kâğıdı her dakika bir manzaraya geçer.
# MrAnduvOS'ta Gece Ufku zaten kuruludur; betik bunu söyleyip çıkar (--zorla ile yine kurar).
# Yönetici yetkisi istemez; yalnız kendi kullanıcının ayarlarını değiştirir.
# Kurulumdan önce değiştirilecek her ayarın eski değeri bir veri dosyasına yazılır (betik olarak çalıştırılmaz);
# --kaldir her ayarı tek tek geri yükler ve sonucu denetler.
set -uo pipefail
BURASI="$(cd "$(dirname "$0")" && pwd)"
HEDEF="${XDG_DATA_HOME:-$HOME/.local/share}/backgrounds/gece-ufku"
YEDEK="$HEDEF/onceki-ayarlar.tsv"
mkdir -p "$HEDEF"
chmod 700 "$HEDEF"

kip="koyu"
zorla=0
gosteri=1
for a in "$@"; do
  case "$a" in --aydinlik) kip="aydinlik";; --kaldir) kip="kaldir";; --zorla) zorla=1;; --sabit) gosteri=0;; esac
done

# MrAnduvOS'ta Gece Ufku sistemin kendisinde gelir (duvar kâğıtları, simgeler, renkler, gösteri).
# Bu paket başka dağıtımlar için; MrAnduvOS'ta kurulursa sistemin ayarlarıyla çakışır.
if [ "$kip" != "kaldir" ] && [ "$zorla" = 0 ] && grep -qs '^ID=mranduvos' /etc/os-release; then
  echo "Gece Ufku MrAnduvOS'ta zaten kurulu; bir şey yapmana gerek yok."
  echo "Yine de bu paketi kurmak istersen: bash kur.sh --zorla"
  exit 0
fi

var() { command -v "$1" >/dev/null 2>&1; }
gs_var() { var gsettings && gsettings list-schemas 2>/dev/null | grep -qx "$1"; }
gs_anahtar_var() { gs_var "$1" && gsettings list-keys "$1" 2>/dev/null | grep -qx "$2"; }

# Yedek satırı: tür<TAB>şema/kanal<TAB>anahtar<TAB>eski değer (değer olduğu gibi, tırnaklarıyla)
yedekle() {
  local tur="$1" yer="$2" anahtar="$3" deger
  # Aynı ayar iki kez kurulursa ilk (asıl) değer korunur
  grep -qF "$tur	$yer	$anahtar	" "$YEDEK" 2>/dev/null && return 0
  case "$tur" in
    gs) deger="$(gsettings get "$yer" "$anahtar" 2>/dev/null)" || return 0 ;;
    xf) deger="$(xfconf-query -c "$yer" -p "$anahtar" 2>/dev/null)" || deger="__YOK__" ;;
    kde) deger="$anahtar" ;;
  esac
  printf '%s\t%s\t%s\t%s\n' "$tur" "$yer" "$anahtar" "$deger" >> "$YEDEK"
}
gs_kur() { gs_anahtar_var "$1" "$2" || return 0; yedekle gs "$1" "$2"; gsettings set "$1" "$2" "$3"; }
xf_kur() { yedekle xf "$1" "$2"; xfconf-query -c "$1" -p "$2" -s "$3" 2>/dev/null || xfconf-query -c "$1" -p "$2" -n -t "${4:-string}" -s "$3"; }

if [ "$kip" = "kaldir" ]; then
  if [ ! -s "$YEDEK" ]; then echo "Kaydedilmiş önceki ayar yok; geri alınacak bir şey bulunmadı."; exit 0; fi
  hata=0
  kde_duvar=0
  while IFS=$'\t' read -r tur yer anahtar deger; do
    case "$tur" in
      gs)
        gsettings set "$yer" "$anahtar" "$deger" 2>/dev/null || { echo "✗ geri alınamadı: $yer $anahtar"; hata=1; continue; }
        [ "$(gsettings get "$yer" "$anahtar" 2>/dev/null)" = "$deger" ] || { echo "✗ doğrulanamadı: $yer $anahtar"; hata=1; } ;;
      xf)
        if [ "$deger" = "__YOK__" ]; then xfconf-query -c "$yer" -p "$anahtar" -r 2>/dev/null || { hata=1; continue; }
          if xfconf-query -c "$yer" -p "$anahtar" >/dev/null 2>&1; then hata=1; fi
        else xfconf-query -c "$yer" -p "$anahtar" -s "$deger" 2>/dev/null || { echo "✗ geri alınamadı: $yer $anahtar"; hata=1; }; fi ;;
      kde)
        # KDE Plasma eski duvar kâğıdını dışarıdan okumaya izin vermez; renk şeması geri alınır, duvar kâğıdı Plasma ayarından seçilir.
        if [ "$yer" = "renk" ] && var plasma-apply-colorscheme; then plasma-apply-colorscheme "$anahtar" >/dev/null 2>&1 || hata=1; fi
        [ "$yer" = "duvar" ] && kde_duvar=1 ;;
    esac
  done < "$YEDEK"
  if [ "$kde_duvar" = 1 ]; then
    # Kısmi geri dönüşü tam başarı gibi göstermeyiz (ChatGPT denetimi K-06)
    echo "KDE Plasma: renk şeması geri alındı. Plasma eski duvar kâğıdını okumaya izin vermediği için duvar kâğıdını Masaüstü ve Duvar Kâğıdı ayarından kendin seçmelisin."
  fi
  if [ "$hata" = 0 ]; then
    mv "$YEDEK" "$YEDEK.geri-alindi"
    if [ "$kde_duvar" = 1 ]; then echo "Öbür ayarlar önceki hâline döndü."; else echo "Önceki ayarlara dönüldü."; fi
  else
    echo "Bazı ayarlar geri alınamadı (yukarıda). Yedek dosyası korunuyor: $YEDEK"
    exit 1
  fi
  exit 0
fi

cp -f "$BURASI"/duvar/*.png "$HEDEF"/
RESIM="$HEDEF/gece-ufku-masaustu-4k.png"
DUVAR="$RESIM"   # GNOME/Cinnamon/MATE'e verilen: tek resim ya da gösteri dosyası
GOSTERI="$HEDEF/gosteri"
if [ "$gosteri" = 1 ] && ls "$BURASI"/manzaralar/*.jpg >/dev/null 2>&1; then
  # XFCE aynı klasördeki resimleri sırayla gösterir: önce Gece Ufku (00-), sonra manzaralar
  rm -rf "$GOSTERI"; mkdir -p "$GOSTERI"
  cp -f "$RESIM" "$GOSTERI/00-gece-ufku.png"
  cp -f "$BURASI"/manzaralar/*.jpg "$GOSTERI"/
  cp -f "$BURASI"/manzaralar/KAYNAK-MANZARALAR.txt "$HEDEF"/ || exit 1
  # GNOME, Cinnamon ve MATE: gösteri dosyası; her resim 58 sn + 2 sn geçiş, başlangıç şimdi (Gece Ufku'yla açılır)
  DUVAR="$HEDEF/gece-ufku-gosteri.xml"
  xml() { printf '%s' "$1" | sed 's/\&/\&amp;/g;s/</\&lt;/g;s/>/\&gt;/g'; }
  resimler=()
  for r in "$GOSTERI"/*; do resimler+=("$(xml "$r")"); done
  {
    date '+<background><starttime><year>%Y</year><month>%-m</month><day>%-d</day><hour>%-H</hour><minute>%-M</minute><second>%-S</second></starttime>'
    n=${#resimler[@]}
    for ((i=0; i<n; i++)); do
      echo "<static><duration>58.0</duration><file>${resimler[$i]}</file></static>"
      echo "<transition type=\"overlay\"><duration>2.0</duration><from>${resimler[$i]}</from><to>${resimler[$(((i+1)%n))]}</to></transition>"
    done
    echo "</background>"
  } > "$DUVAR"
fi
masaustu="${XDG_CURRENT_DESKTOP:-}${DESKTOP_SESSION:-}"
masaustu="${masaustu,,}"
uygulanan=()

if gs_var org.gnome.desktop.background; then
  gs_kur org.gnome.desktop.background picture-uri "'file://$DUVAR'"
  gs_kur org.gnome.desktop.background picture-uri-dark "'file://$DUVAR'"
  gs_kur org.gnome.desktop.background picture-options "'zoom'"
  if [ "$kip" = "koyu" ]; then gs_kur org.gnome.desktop.interface color-scheme "'prefer-dark'"
  else gs_kur org.gnome.desktop.interface color-scheme "'default'"; fi
  gs_kur org.gnome.desktop.interface accent-color "'red'"   # GNOME 47+
  uygulanan+=("GNOME")
fi
if gs_var org.cinnamon.desktop.background; then
  gs_kur org.cinnamon.desktop.background picture-uri "'file://$DUVAR'"
  gs_kur org.cinnamon.desktop.background.slideshow slideshow-enabled false   # gösteri dosyası kendisi döner
  uygulanan+=("Cinnamon")
fi
if gs_var org.mate.background; then
  gs_kur org.mate.background picture-filename "'$DUVAR'"; uygulanan+=("MATE")
fi
if var xfconf-query && [[ "$masaustu" == *xfce* ]]; then
  # Her ekran ve çalışma alanının duvar kâğıdı ayrı ayrı yedeklenir
  while read -r ozellik; do
    if [ "$DUVAR" != "$RESIM" ]; then
      xf_kur xfce4-desktop "$ozellik" "$GOSTERI/00-gece-ufku.png"
      kok="${ozellik%last-image}"
      xf_kur xfce4-desktop "${kok}backdrop-cycle-enable" true bool
      xf_kur xfce4-desktop "${kok}backdrop-cycle-period" 1 int        # 1 = dakika
      xf_kur xfce4-desktop "${kok}backdrop-cycle-timer" 1 uint
      xf_kur xfce4-desktop "${kok}backdrop-cycle-random-order" false bool
    else
      xf_kur xfce4-desktop "${ozellik%last-image}backdrop-cycle-enable" false bool || exit 1
      xf_kur xfce4-desktop "$ozellik" "$RESIM"
    fi
  done < <(xfconf-query -c xfce4-desktop -l | grep -E 'last-image$')
  [ "$kip" = "koyu" ] && xf_kur xsettings /Net/ThemeName "Adwaita-dark"
  uygulanan+=("XFCE")
fi
if var plasma-apply-wallpaperimage; then
  eski="$(kreadconfig5 --file kdeglobals --group General --key ColorScheme 2>/dev/null || kreadconfig6 --file kdeglobals --group General --key ColorScheme 2>/dev/null || true)"
  [ -n "$eski" ] && yedekle kde renk "$eski"
  yedekle kde duvar "-"   # geri alınamayan ayar; --kaldir kullanıcıya açıkça söyler
  plasma-apply-wallpaperimage "$RESIM" >/dev/null
  if [ "$kip" = "koyu" ]; then plasma-apply-colorscheme BreezeDark >/dev/null 2>&1 || true
  else plasma-apply-colorscheme BreezeLight >/dev/null 2>&1 || true; fi
  uygulanan+=("KDE Plasma")
fi

[ -f "$YEDEK" ] && chmod 600 "$YEDEK"
if [ "${#uygulanan[@]}" -gt 0 ]; then
  echo "Gece Ufku uygulandı (${uygulanan[*]}, $kip)."
  [ "$DUVAR" != "$RESIM" ] && echo "Duvar kâğıdı her dakika bir manzaraya geçer. Yalnız Gece Ufku için: bash kur.sh --sabit"
  echo "Geri almak için: bash kur.sh --kaldir"
  [[ " ${uygulanan[*]} " == *" KDE Plasma"* ]] && echo "Not: KDE Plasma'da --kaldir renk şemasını geri alır; eski duvar kâğıdını Plasma ayarından seçersin."
else
  echo "Masaüstü tanınmadı. Duvar kâğıtları burada: $HEDEF"
fi
