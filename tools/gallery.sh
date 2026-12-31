#!/usr/bin/env bash
# v1.0 | Regenerate the linked README slideshow from the gallery headings.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mapfile -t frames < <(sed -n 's/^!.*(images\/\([^)]*\.jpg\))$/\1/p' docs/gallery.md)
mapfile -t titles < <(sed -n 's/^## //p' docs/gallery.md)
count=${#frames[@]}
[[ $count -gt 0 && $count -eq ${#titles[@]} ]]
for i in "${!frames[@]}"; do
    title=${titles[i]}
    printf -v seq '%02d  /  %02d' "$((i+1))" "$count"
    printf -v file '%04d' "$i"
    convert "docs/images/${frames[i]}" -resize '704x416^' -gravity center -extent 704x416 \
        -background '#111b1d' -gravity south -splice 0x54 \
        -gravity northwest -font DejaVu-Sans-Mono-Bold -pointsize 16 -fill '#ffba53' -annotate +18+433 "${title%% · *}" \
        -fill '#f5f3eb' -font DejaVu-Sans-Bold -pointsize 18 -annotate +131+430 "${title#* · }" \
        -gravity northeast -font DejaVu-Sans-Mono-Bold -pointsize 15 -fill '#8dd6bc' -annotate +18+434 "$seq" \
        -draw "rectangle 0,467 $((704*(i+1)/count)),469" +dither -colors 128 "$tmp/$file.gif"
done
convert -delay 325 "$tmp"/*.gif -loop 0 docs/images/gallery.gif
