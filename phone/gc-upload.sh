#!/data/data/com.termux/files/usr/bin/bash
# 성장달력 앨범의 새 사진을 줄이고(긴 변 1200px) 위치정보를 지운 뒤 GitHub photos/ 폴더에 올린다.
# 사진 파일 이름: 찍은날짜-시각.jpg  (예: 2026-12-09-102133.jpg)
set -u
DIR="${1:-$HOME/storage/shared/DCIM/성장달력}"
[ -d "$DIR" ] || DIR="$HOME/storage/shared/Pictures/성장달력"
REPO="taetaechocho/taetaechocho.github.io"
TOKEN="$(cat "$HOME/.gc_token" 2>/dev/null)"
DONE="$HOME/.gc_done"
TMP="$HOME/.gc_tmp"; mkdir -p "$TMP"; touch "$DONE"
[ -n "$TOKEN" ] || { echo "토큰 없음: ~/.gc_token"; exit 1; }
[ -d "$DIR" ] || { echo "폴더 없음: $DIR"; exit 1; }
n=0
for f in "$DIR"/*; do
  case "${f,,}" in *.jpg|*.jpeg|*.png|*.heic|*.webp) ;; *) continue;; esac
  grep -qxF "$f" "$DONE" && continue
  t="$(magick identify -format '%[EXIF:DateTimeOriginal]' "$f" 2>/dev/null | head -1)"
  if [[ "$t" =~ ^([0-9]{4}):([0-9]{2}):([0-9]{2})\ ([0-9]{2}):([0-9]{2}):([0-9]{2}) ]]; then
    name="${BASH_REMATCH[1]}-${BASH_REMATCH[2]}-${BASH_REMATCH[3]}-${BASH_REMATCH[4]}${BASH_REMATCH[5]}${BASH_REMATCH[6]}"
  else
    name="$(date -r "$f" +%Y-%m-%d-%H%M%S)"
  fi
  out="$TMP/$name.jpg"
  magick -quiet "$f" -auto-orient -resize '1200x1200>' -strip -quality 80 "$out" 2>/dev/null || continue
  { printf '{"message":"사진 %s","content":"' "$name"; base64 -w0 "$out"; printf '"}'; } > "$TMP/body.json"
  code=$(curl -s -o "$TMP/resp.json" -w '%{http_code}' -X PUT \
    -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
    --data-binary @"$TMP/body.json" "https://api.github.com/repos/$REPO/contents/photos/$name.jpg")
  if [ "$code" = 201 ] || [ "$code" = 422 ]; then echo "$f" >> "$DONE"; n=$((n+1)); else echo "실패 $code: $f"; fi
  rm -f "$out" "$TMP/body.json"
done
echo "올린 사진 ${n}장"
command -v termux-toast >/dev/null && termux-toast "성장달력 사진 ${n}장 올림"
exit 0
