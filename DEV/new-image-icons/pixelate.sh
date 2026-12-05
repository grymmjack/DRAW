#!/bin/bash
# pixelate2.sh <src.png> <out.png> <size> <colors>: flatten the photo, area-average down,
# few colours, hard alpha, then a 1px dark outline outside the silhouette.
src=$1 out=$2 n=$3 c=$4
t=$(mktemp -d)
s=$(magick identify -format '%[fx:max(w,h)]' "$src")
i=$((n-2))   # leave room for the outline
magick "$src" -background none -gravity center -extent ${s}x${s} \
  -kuwahara 4 -filter Box -resize ${i}x${i} -modulate 104,140 -sigmoidal-contrast 3,50% \
  -channel A -threshold 45% +channel -dither None -colors $c \
  -gravity center -background none -extent ${n}x${n} $t/a.png
# outline: dilate the alpha by 1 (4-neighbour), paint it dark, put the art on top
magick $t/a.png -alpha extract -morphology Dilate Diamond:1 $t/m.png
magick -size ${n}x${n} xc:'rgb(16,16,22)' $t/m.png -alpha off -compose CopyOpacity -composite $t/o.png
magick $t/o.png $t/a.png -compose Over -composite $out
rm -rf $t
