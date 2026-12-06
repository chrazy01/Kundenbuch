#!/bin/sh
# Veröffentlicht quellcode/dist/ im Repository (danach committen und pushen).
#   sh quellcode/deploy.sh test   -> Testversion in test/ (roter Balken, Bilderkennung an)
#   sh quellcode/deploy.sh live   -> richtige App im Hauptordner (Bilderkennung aus, Cache-Version +1)
set -e
Q="$(cd "$(dirname "$0")" && pwd)"; R="$(dirname "$Q")"; D="$Q/dist"
[ -f "$D/index.html" ] || { echo "Zuerst sh quellcode/build.sh"; exit 1; }
case "$1" in
test)
  mkdir -p "$R/test" && cp -r "$D/." "$R/test/"
  python3 - "$R/test" <<'PY'
import re, sys, time
t = sys.argv[1]
p = t + "/index.html"; s = open(p).read()
s = s.replace("<title>Kundenbuch</title>", "<title>Kundenbuch TEST</title>", 1).replace('content="Kundenbuch">', 'content="KB Test">', 1)
s = s.replace("<body>", '<body>\n<div class="testbanner">TESTVERSION – zum Ausprobieren. Die richtige App: <a href="../" style="color:#fff">chrazy01.github.io/Kundenbuch</a></div>', 1)
open(p, "w").write(s)
m = t + "/manifest.webmanifest"; x = open(m).read()
x = re.sub(r'"name":\s*"[^"]*"', '"name": "Kundenbuch TEST"', x); x = re.sub(r'"short_name":\s*"[^"]*"', '"short_name": "KB Test"', x); open(m, "w").write(x)
w = t + "/sw.js"; x = open(w).read(); open(w, "w").write(re.sub(r'const CACHE = "[^"]*"', 'const CACHE = "kundenbuch-test-%d"' % int(time.time()), x))
PY
  echo "Testversion aktualisiert: test/" ;;
live)
  python3 - "$R" "$D" "$Q" <<'PY'
import re, sys
r, d, q = sys.argv[1:4]
s = open(d + "/index.html").read().replace("const OCR_ON = true;", "const OCR_ON = false;")   # Bilderkennung nur im Test
open(r + "/index.html", "w").write(s)
cur = re.search(r'kundenbuch-v(\d+)', open(r + "/sw.js").read()); n = int(cur.group(1)) + 1 if cur else 1
for f in (r + "/sw.js", q + "/src/sw.js"):
    x = open(f).read(); open(f, "w").write(re.sub(r'const CACHE = "kundenbuch-v\d+"', 'const CACHE = "kundenbuch-v%d"' % n, x))
print("richtige App aktualisiert, Cache-Version v%d" % n)
PY
  ;;
*) echo "Aufruf: sh quellcode/deploy.sh test|live"; exit 1 ;;
esac
