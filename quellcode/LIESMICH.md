# Quellcode

Ausführliche Übergabe: siehe `../CLAUDE.md`.

- `src/` – Quellen der App (`index.html` ist immer der neueste Stand)
- `ocr/` – Texterkennung für «Bild/Foto einlesen» (nur Testversion)
- `build.sh` – baut `dist/` (braucht Node.js; installiert beim ersten Mal Firebase + esbuild)
- `deploy.sh test|live` – kopiert `dist/` in die Testversion oder die richtige App
