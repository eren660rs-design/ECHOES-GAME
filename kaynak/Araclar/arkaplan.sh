#!/bin/bash
# Bölüm 2-3 arka planları (c2_bg*, c3_bg*). Küçük kaynaktaki JPEG bloklarını temizleyip büyütür. Yalnız yeniden üretmek için ffmpeg gerekir.
set -euo pipefail
cd "$(dirname "$0")/.."
for b in 2 3; do i=0; for x in 22 182 342; do
  ffmpeg -v error -y -i "../oyun görselleri/hareketler/b${b}_cevre.jpeg" -vf "crop=148:62:$x:51,format=yuv444p,deblock=filter=strong:block=8:alpha=0.12:beta=0.07:gamma=0.06:delta=0.06,nlmeans=s=2.2:p=5:pc=3:r=11,scale=1850:780:flags=bicubic,gblur=sigma=3.4,cas=0.8,eq=saturation=1.12,deband=1thr=0.015:2thr=0.015:3thr=0.015,noise=alls=3:allf=u" -frames:v 1 -q:v 2 -update 1 "Varliklar/c${b}_bg$i.jpg"
  i=$((i+1)); done; done
