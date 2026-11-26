#!/bin/bash
# 9:16 versions of the owner's 16:9 5 Mukhi videos for Meta Reels/Stories ads.
# Usage: bash make_5mukhi_vertical.sh <src-name> <retail|wholesale>
# Lucky Draw videos (v7-v11) and the "Rs.200 se Rs.1" videos (v0, v1) are not used until legal review / claim fix.
set -e
cd "$(dirname "$0")"
F=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
FS=/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf
GOLD=0xF5C542
src=$1; kind=$2
if [ "$kind" = wholesale ]; then
  T1='DEALERS - WHOLESALE RATE'; T2='5 Mukhi Rudraksha - Rs.1 / piece'
  B1='WhatsApp 91318 05622'; B2='Quantity + city bhejo, transport quote pao'
  B3='Same Rs.1 rate  |  Bulk = lower transport  |  Till 6 March 2027'
else
  T1='MAHA SHIVRATRI OFFER'; T2='5 Mukhi Rudraksha - Rs.1 / piece'
  B1='Order - kanhaasa.com'; B2='WhatsApp 91318 05622'
  B3='Prepaid only  |  Shipping Rs.100 / order  |  Till 6 March 2027'
fi
mkdir -p export/vertical
ffmpeg -y -loglevel error -i "raw/5mukhi-user/$src.mp4" -filter_complex "
 [0:v]split[a][b];
 [a]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=28:4,eq=brightness=-0.25[bg];
 [b]scale=1080:-2[fg];
 [bg][fg]overlay=0:(H-h)/2,
 drawtext=fontfile=$F:text='$T1':fontcolor=$GOLD:fontsize=60:x=(w-tw)/2:y=330,
 drawtext=fontfile=$F:text='$T2':fontcolor=white:fontsize=54:x=(w-tw)/2:y=440,
 drawtext=fontfile=$FS:text='$B1':fontcolor=$GOLD:fontsize=64:x=(w-tw)/2:y=1360,
 drawtext=fontfile=$F:text='$B2':fontcolor=white:fontsize=40:x=(w-tw)/2:y=1460,
 drawtext=fontfile=$F:text='$B3':fontcolor=white@0.8:fontsize=29:x=(w-tw)/2:y=1560,
 fade=t=out:st=9.7:d=0.4,format=yuv420p[v]" -map "[v]" -map 0:a? -c:v libx264 -preset medium -crf 21 -c:a aac -b:a 128k -movflags +faststart "export/vertical/ka-5mukhi-$src-$kind-9x16.mp4"
