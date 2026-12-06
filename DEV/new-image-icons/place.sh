#!/bin/bash
Q=$1 D=$2 P=$3
declare -A F=( [ansi]=ansi [apple2]=apple-ii [mac]=mac [atari2600]=atari-2600 [atari8bit]=atari-800 [atarist]=atari-st [amiga]=amiga-500 [bbc]=bbc-micro [c64]=c64 [vic20]=vic-20 [teletext]=teletext [zx]=zx-spectrum [cpc]=cpc-464 [pc]=ibm-pc [pcat]=ibm-pc-at [gameboy]=game-boy [nes]=nes [snes]=snes [genesis]=genesis [msx]=msx [pico8]=pico-8 [tic80]=tic-80 )
for k in "${!F[@]}"; do magick $Q/$k.png -define png:color-type=6 PNG32:$D/${F[$k]}.png; done
declare -A I=( [01]=ansi [02]=ansi [03]=apple-ii [04]=apple-ii [05]=mac [06]=atari-2600 [07]=atari-800 [08]=atari-800 [11]=atari-st [12]=atari-st [13]=atari-st [14]=amiga-500 [15]=amiga-500 [16]=amiga-500 [17]=bbc-micro [18]=c64 [19]=c64 [21]=vic-20 [22]=teletext [23]=zx-spectrum [24]=cpc-464 [25]=ibm-pc [26]=ibm-pc-at [27]=ibm-pc-at [28]=ibm-pc-at [29]=ibm-pc-at [30]=ibm-pc-at [31]=ibm-pc-at [32]=game-boy [33]=nes [34]=snes [35]="SEGA Genesis" [36]=msx [37]=pico-8 [38]=tic-80 )
for n in "${!I[@]}"; do f=$(ls $P/$n-*.nip); grep -q '^ICON=' $f && sed -i "s/^ICON=.*/ICON=${I[$n]}/" $f || sed -i "/^NOTE=/a ICON=${I[$n]}" $f; done
