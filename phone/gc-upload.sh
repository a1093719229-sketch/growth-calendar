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
# 사진을 한꺼번에 넣으면 매크로가 여러 번 실행된다. 한 번에 하나만 돌고, 도는 중에 또 불리면 끝난 뒤 한 번 더 돈다.
LOCK="$HOME/.gc_lock"; AGAIN="$HOME/.gc_again"
if ! mkdir "$LOCK" 2>/dev/null; then
  if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +20 2>/dev/null)" ]; then rm -rf "$LOCK"; mkdir "$LOCK"; else touch "$AGAIN"; exit 0; fi
fi
trap 'rm -rf "$LOCK"' EXIT
sleep 3
n=0; fail=0
while :; do
rm -f "$AGAIN"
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
  for try in 1 2 3; do
    code=$(curl -s -o "$TMP/resp.json" -w '%{http_code}' -X PUT \
      -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
      --data-binary @"$TMP/body.json" "https://api.github.com/repos/$REPO/contents/photos/$name.jpg")
    case "$code" in 409|5??|000) sleep $((try*3));; *) break;; esac
  done
  if [ "$code" = 201 ] || [ "$code" = 422 ]; then echo "$f" >> "$DONE"; n=$((n+1)); else echo "실패 $code: $f"; fail=$((fail+1)); fi
  rm -f "$out" "$TMP/body.json"
  sleep 1
done
[ -e "$AGAIN" ] || break
done
msg="올린 사진 ${n}장"; [ "$fail" -gt 0 ] && msg="$msg, 실패 ${fail}장 (다시 실행하면 이어서 올려요)"; echo "$msg"
command -v termux-toast >/dev/null && termux-toast "성장달력 $msg"
exit 0
