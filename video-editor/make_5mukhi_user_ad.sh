#!/bin/bash
# Kanha ASA - 5 Mukhi Rs.1 ad cut from the owner's own videos (Drive "KA Video Inbox").
# Outputs: 16:9 cut (feed / YouTube) and a 9:16 version (Reels / Stories).
# The "Rs.200 se ab sirf Rs.1" shots are left out on purpose: the product has no Rs.200 price on the site.
set -e
cd "$(dirname "$0")"
S=raw/5mukhi-user
mkdir -p seg6 export
F=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
FS=/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf
GOLD=0xF5C542

# cut name src start dur  (16:9, 1920x1080, with its own audio, short fades)
cut() {
  ffmpeg -y -loglevel error -ss "$3" -t "$4" -i "$S/$2.mp4" \
    -vf "scale=1920:1080,setsar=1,fps=30,fade=t=in:st=0:d=0.2,fade=t=out:st=$(python3 -c "print($4-0.2)"):d=0.2,format=yuv420p" \
    -af "afade=t=in:d=0.15,afade=t=out:st=$(python3 -c "print($4-0.15)"):d=0.15,aresample=48000" \
    -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 160k -ac 2 "seg6/$1.mp4"
}
cut 1 v5 0.0 3.2   # hook: "apne liye 5 mukhi rudraksha"
cut 2 v3 0.0 5.6   # floating beads: "5 mukhi rudraksha" -> "sirf Rs.1 prati dana"
cut 3 v2 0.0 3.5   # hands: "5 mukhi rudraksha - sirf Rs.1/dana"
cut 4 v2 6.0 2.6   # plate: "transport kharch retail Rs.100 | wholesale"
cut 5 v1 7.6 2.5   # end card: Kanha ASA, www.kanhaasa.com, Shop now

printf "file '%s.mp4'\n" 1 2 3 4 5 > seg6/list.txt
ffmpeg -y -loglevel error -f concat -safe 0 -i seg6/list.txt -c copy -movflags +faststart export/kanha-asa-5mukhi-ad-16x9.mp4

# 9:16 version: blurred fill, video in the middle, offer text above and CTA below
ffmpeg -y -loglevel error -i export/kanha-asa-5mukhi-ad-16x9.mp4 -filter_complex "
 [0:v]split[a][b];
 [a]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=28:4,eq=brightness=-0.25[bg];
 [b]scale=1080:-2[fg];
 [bg][fg]overlay=0:(H-h)/2,
 drawtext=fontfile=$F:text='MAHA SHIVRATRI OFFER':fontcolor=$GOLD:fontsize=74:x=(w-tw)/2:y=330,
 drawtext=fontfile=$F:text='5 Mukhi Rudraksha - Rs.1 / piece':fontcolor=white:fontsize=54:x=(w-tw)/2:y=440,
 drawtext=fontfile=$FS:text='Order - kanhaasa.com':fontcolor=$GOLD:fontsize=66:x=(w-tw)/2:y=1360,
 drawtext=fontfile=$F:text='WhatsApp 91318 05622':fontcolor=white:fontsize=56:x=(w-tw)/2:y=1460,
 drawtext=fontfile=$F:text='Prepaid only  |  Shipping extra  |  Valid till 6 March 2027':fontcolor=white@0.8:fontsize=29:x=(w-tw)/2:y=1560,
 format=yuv420p[v]" -map "[v]" -map 0:a -c:v libx264 -preset medium -crf 20 -c:a copy -movflags +faststart export/kanha-asa-5mukhi-ad-9x16.mp4
