#!/usr/bin/env bash
# Gece Ufku ortak Swift kodunun denetim testlerini macOS'ta çalıştırır.
set -euo pipefail
cd "$(dirname "$0")"
cp ../Ortak/*.swift Sources/GeceUfkuTestleri/
# Mac ve saat aynı ortak kodu kullanmalı
cmp ../Ortak/Motifler.swift ../../apple-watch/Ortak/Motifler.swift
cmp ../Ortak/RamazanVakti.swift ../../apple-watch/Ortak/RamazanVakti.swift
swift run -c release GeceUfkuTestleri "$PWD/vakitler-81-il-ramazan-2027.json"
