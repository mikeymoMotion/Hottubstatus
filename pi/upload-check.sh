#!/bin/bash
# Tries a few kinds of upload to find out what the web host's firewall blocks.
# 406 = blocked by the firewall. 400/401/200/502 = got through to the site.
cd "$(dirname "$0")"

read -r SITE KEY < <(python3 -c '
import configparser
c = configparser.ConfigParser(); c.read("config.ini"); s = c["fridgecam"]
print(s.get("site_url").strip().rstrip("/"), s.get("camera_key").strip())')
URL="$SITE/?api=fridge-photo"
UA="Mozilla/5.0 (X11; Linux aarch64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36 fridgecam/1.0"

[ -f latest.jpg ] || python3 fridgecam.py --snap > /dev/null

# A copy of the photo without the camera's hidden details (EXIF), like a phone upload.
python3 - <<'EOF'
data = open("latest.jpg", "rb").read()
out, i = bytearray(data[:2]), 2
while i + 4 <= len(data) and data[i] == 0xFF:
    marker = data[i + 1]
    if marker == 0xDA:  # start of the image itself: keep everything from here
        break
    length = int.from_bytes(data[i + 2:i + 4], "big")
    if not 0xE1 <= marker <= 0xEF:  # drop EXIF and other metadata blocks
        out += data[i:i + 2 + length]
    i += 2 + length
out += data[i:]
open("noexif.jpg", "wb").write(out)
EOF

check() {
  local label="$1"; shift
  local code
  code=$(curl -s -o /tmp/fridgecam-check.txt -w "%{http_code}" -A "$UA" "$@")
  echo "$label: $code"
}

echo "Checking $SITE ..."
check "1. Read the drink list         " "$SITE/?api=fridge"
check "2. Password only, no photo     " -X POST --form-string "key=$KEY" "$URL"
check "3. Photo with camera details   " -X POST --form-string "key=$KEY" -F "photo=@latest.jpg;type=image/jpeg;filename=fridge.jpg" "$URL"
check "4. Photo without details       " -X POST --form-string "key=$KEY" -F "photo=@noexif.jpg;type=image/jpeg;filename=fridge.jpg" "$URL"
check "5. Like 4, plus browser headers" -X POST --form-string "key=$KEY" -F "photo=@noexif.jpg;type=image/jpeg;filename=fridge.jpg" \
  -H "Accept: application/json, text/plain, */*" -H "Accept-Language: en-US,en;q=0.9" \
  -H "Origin: $SITE" -H "Referer: $SITE/" "$URL"
rm -f noexif.jpg /tmp/fridgecam-check.txt
echo "Done. Send these results to Claude."
