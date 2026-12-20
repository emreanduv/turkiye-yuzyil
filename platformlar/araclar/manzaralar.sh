#!/usr/bin/env bash
# MrAnduvOS'un manzara duvar kâğıtlarını (emreanduv/mranduvos tasarim/duvar/foto + gercekci) çeker.
# Tek kaynak MrAnduvOS'tur: orada eklenen her yeni manzara derlemede buraya da gelir.
# Kullanım: bash platformlar/araclar/manzaralar.sh <hedef klasör>
# Çıktı: <hedef>/*.jpg, <hedef>/KAYNAK-MANZARALAR.txt, <hedef>/manzaralar.sha256 (içerik özeti)
set -euo pipefail
HEDEF="${1:?hedef klasör gerekli}"
GECICI="$(mktemp -d)"
trap 'rm -rf "$GECICI"' EXIT
git clone -q --branch main --depth 1 --filter=blob:none --sparse https://github.com/emreanduv/mranduvos "$GECICI/os"
anahtar="$(git -C "$GECICI/os" ls-tree HEAD tasarim/duvar/{foto,gercekci,KAYNAK.txt} | shasum -a 256 | cut -d' ' -f1)"
if [ "$HEDEF" = --anahtar ]; then echo "$anahtar"; exit 0; fi
git -C "$GECICI/os" sparse-checkout set tasarim/duvar/foto tasarim/duvar/gercekci
mkdir -p "$HEDEF"
rm -f "$HEDEF"/*.jpg
D="$GECICI/os/tasarim/duvar"
cp "$D"/foto/*.jpg "$D"/gercekci/*.jpg "$HEDEF"/
git -C "$GECICI/os" show HEAD:tasarim/duvar/KAYNAK.txt > "$HEDEF/KAYNAK-MANZARALAR.txt"
(cd "$HEDEF" && shasum -a 256 *.jpg KAYNAK-MANZARALAR.txt | shasum -a 256 | cut -d' ' -f1) > "$HEDEF/manzaralar.sha256"
test -s "$HEDEF/KAYNAK-MANZARALAR.txt"
echo "$anahtar" > "$HEDEF/manzaralar-kaynak.txt"
echo "manzara: $(ls "$HEDEF"/*.jpg | wc -l) · özet $(cat "$HEDEF/manzaralar.sha256")"
