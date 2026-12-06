#!/bin/sh
# Baut quellcode/dist/ aus quellcode/src/ (Firebase mit esbuild bündeln, Dateien kopieren).
# Einmalig vorher: cd quellcode && npm install
set -e
cd "$(dirname "$0")"
[ -d node_modules ] || npm install --no-audit --no-fund
rm -rf dist && mkdir -p dist/ocr
./node_modules/.bin/esbuild src/fb-entry.js --bundle --minify --format=iife --target=es2020 --outfile=dist/fb.js --log-level=warning
cp src/index.html src/manifest.webmanifest src/sw.js dist/
cp icons/*.png dist/
cp ocr/* dist/ocr/
echo "gebaut: quellcode/dist"
