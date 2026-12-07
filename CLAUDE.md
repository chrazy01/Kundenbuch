# Kundenbuch – Projektwissen für Claude

Diese Datei ist die Übergabe für jeden neuen Chat. Zuerst lesen, dann arbeiten.

## Worum es geht
- Web-App «Kundenbuch» für Christian (Akquise von Eier-Lieferkunden: Supermärkte/Märkte, v.a. Niedersachsen und Hamburg). **Akquise, nicht Lieferung** – Lieferdetails interessieren nicht, nur Neubelieferung (erster Liefertermin) und Besuche.
- Benutzt auf PC, iPad (als Web-App auf dem Home-Bildschirm) und Android-Handy. Auch Kathi (Familie) nutzt die App.
- Sprache: Deutsch, **Schweizer Schreibweise mit «ss»** (kein ß) in Antworten an Christian. In der App selbst stehen deutsche Adressen (Straße usw. darf dort vorkommen, z.B. in Beispielen).
- Christian ist kein Programmierer: kurze, klare Anleitungen, Schritt für Schritt. Keine Computersteuerung (Maus/Tastatur/Bildschirm) vorschlagen.

## Adressen
- Richtige App: https://chrazy01.github.io/Kundenbuch/
- Testversion: https://chrazy01.github.io/Kundenbuch/test/ (roter Balken «TESTVERSION»)
- Repository: github.com/chrazy01/Kundenbuch (öffentlich, GitHub Pages aus `main`, Ordner `/`)
- Firebase-Projekt: `eier-kundenbuch` (Spark-Plan, kostenlos), Firestore-Standort europe-west3 (Frankfurt)

## Arbeitsweise (wichtig)
1. Änderungen **zuerst in die Testversion** (`test/`). Christian probiert sie aus.
2. Erst wenn er «übernehmen» / «in die richtige App» sagt, in den Hauptordner.
3. Sagt er ausdrücklich «am Original» / «in der richtigen App», direkt live.
4. Nach jeder Live-Änderung die Cache-Version in `sw.js` erhöhen (macht `deploy.sh live` automatisch). Hinweis an ihn: App neu öffnen, ggf. ganz schliessen.
5. Commits mit Name `chrazy01`, E-Mail `chrazy01@users.noreply.github.com`.

## Aufbau
```
/                 richtige App (index.html, fb.js, sw.js, manifest, Icons)
/test/            Testversion (gleich aufgebaut + ocr/)
/quellcode/src/   Quellen: index.html (ganze App: HTML+CSS+JS), fb-entry.js, firebase-config.js, sw.js, manifest
/quellcode/ocr/   Texterkennung (tesseract.js 5, nur Deutsch, selbst gehostet)
/quellcode/icons/ App-Symbole
/quellcode/build.sh   baut quellcode/dist/ (npm install + esbuild)
/quellcode/deploy.sh  test | live
```
Ablauf:
```sh
cd quellcode && sh build.sh            # baut dist/
sh deploy.sh test                       # -> ../test/
sh deploy.sh live                       # -> ../ (OCR aus, Cache-Version +1)
cd .. && git add -A && git commit -m "..." && git push origin HEAD:main
```
- `quellcode/src/index.html` ist immer der neueste Stand (auch Dinge, die erst im Test sind).
- **Bilderkennung («Bild/Foto einlesen») ist nur im Test**: Schalter `const OCR_ON = true;` in index.html; `deploy.sh live` setzt ihn auf `false`. Christian will sie vorerst nicht live.
- `fb.js` = Firebase JS SDK 12.19.0, mit esbuild 0.24.0 gebündelt (IIFE, target es2020). Stellt `window.FB` bereit (signIn, signOut, reset, onAuth, userRoot). Firestore mit persistentem Offline-Cache.

## Daten (Firestore)
Alles unter `users/{uid}/…` (Sicherheitsregel: nur der eingeloggte Nutzer selbst):
- `kunden` – name, kette, kundennr, gln, strasse, plz, ort, leiter, stv, tel, email, status (Potenziell/Angebot/Kunde/Kein Interesse), regie (Ja/Nein), kaufmann, erstDatum/erstZeit/erstZeitBis (Neubelieferung) + erst, thumb, notizen[] {id,text,kat,pin,datum}, geo {lat,lon,a}, geloescht, erstellt, geaendert
- `termine` – kundeId (leer = ohne Kunde, dann titel), typ (Besuch/Telefonat/Sonstiges/Neubelieferung), start, notiz, …
- `bilder` – Kundenbilder als komprimierte Data-URLs (Cloud Storage braucht Blaze-Plan, darum Firestore)
- `zertifikate` – titel, data (bis ~800 KB), thumb, pos, datum
- `touren` – vergangene Touren (siehe Funktionen)
- `meta/tour` – stops [{kundeId, state offen/besucht/übersprungen, besuchtAm, notizId, terminId}], start {typ pos/addr, addr, back, lat, lon}

Regeln (in Firebase veröffentlicht):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```
Firebase-Login: E-Mail/Passwort. Autorisierte Domain `chrazy01.github.io` ist eingetragen. Die Firebase-Konfiguration in `firebase-config.js` ist öffentlich und unkritisch (Schutz über Login + Regeln).

## Funktionen (Stand Dezember 2026)
- Kundenliste mit Suche, Status-Filter, Sortierung (Name, Ort, PLZ, Kundennummer, Bearbeitung) + Richtung ↑/↓ (auf dem Gerät gemerkt)
- Kundenmaske: Kundennummer automatisch kleinste freie ab 1 (änderbar, keine Doppelten), GLN (13 Ziffern, nur Hinweis), Regiemarkt Ja/Nein + Kaufmann, Neubelieferung (Datum, Uhrzeit oder Zeitfenster, alles optional), Enter speichert NICHT
- «Adresse suchen» (OpenStreetMap/Nominatim) – weiss; «Im Netz suchen» (Google Maps) – gelb; «Infos einfügen» mit Text-Erkennung (Adresse, Tel., E-Mail); «Aus Zwischenablage einfügen»; reiner Google-Maps-Link -> startet Adresssuche
- Bilder: Titelbild + weitere Bilder mit Notiz, Einfügen/Hineinziehen
- Notizen: «Wichtig» = roter Rahmen, sonst grau
- Kalender: Neubelieferung rot+fett, Besuch blau, Telefonat gelb, Sonstiges grün; Termine auch ohne Kunde (eigener Titel); Neubelieferung im Termin-Dialog (mit Kunde -> beim Kunden gespeichert, ohne Kunde -> eigener Termin)
- Zertifikate (Button links von «Kalender»): hochladen, Vollbild zum Vorzeigen, wischen, umbenennen, sortieren, löschen
- Tagestour: Stopps, Besucht (legt Besuch-Termin an), Überspringen, Google Maps «Ganze Tour», **Route optimieren** (Startort Standort/Adresse, optional zurück zum Start; Nominatim für Koordinaten, OSRM für Fahrzeiten, sonst Luftlinie; exakt bis 13 Stopps)
- Vergangene Touren (Knopf in der Tagestour links von «Kalender»): «Tour beenden» speichert die Tour in `touren` {beendet, start, stops[{kundeId,name,kundennr,adresse,state,besuchtAm,notiz}]}; Ansicht zum Aufklappen, Name -> Kundenkarte, Tour löschen; im Export enthalten
- Navigation: Zurück-Knopf oben links führt zur vorherigen Seite (Verlauf in `navStack`, Kundenmaske wird übersprungen, auch Handy-Zurück-Geste via popstate); Eierlogo ganz oben links auf jeder Seite führt zur Hauptseite
- Papierkorb, Export/Import (JSON, inkl. Zertifikate), PWA/offline
- Design: hellgrau, schwarz, Gelb #FED100; Logo als SVG (Ei-Symbol)

## Bewusst NICHT gewünscht
- Keine fremden Zusatzdienste/«Helfer» (z.B. Cloudflare-Proxy zum Auslesen von Webseiten) – abgelehnt.
- Kein App-Store (kostet), keine kostenpflichtigen Dienste.

## Testen ohne echte Datenbank
In der Cloud-Umgebung ist Firebase nicht erreichbar. Bewährt: `fb.js` per Playwright-Route durch ein Mock ersetzen (im Speicher, `window.__store` als Map von Pfad -> Dokument), Login mit beliebigen Daten, dann Klicks durchspielen. Externe Dienste (Nominatim, OSRM) ebenfalls per Route nachstellen. Ein Mock liegt nicht im Repo – bei Bedarf neu schreiben (onSnapshot, get, set, update, delete, collection, doc, where).
