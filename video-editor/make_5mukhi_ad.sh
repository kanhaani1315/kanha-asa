#!/bin/bash
# Kanha ASA - 5 Mukhi Rs.1 Shivratri offer ad (9:16, 1080x1920, ~18s)
# Uses the real product photos from kanhaasa.com (raw/5mukhi/).
set -e
cd "$(dirname "$0")"
mkdir -p seg5 export
F=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
FS=/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf
GOLD=0xF5C542
BG=0x2a1606
R=raw/5mukhi

# photo segment: name img dur line1 line2 [fill]
photo() {
  local name=$1 img=$2 dur=$3 l1=$4 l2=$5 fill=${6:-0}
  local frames=$(python3 -c "print(int($dur*30))")
  local pic
  if [ "$fill" = 1 ]; then
    # full-bleed photo (crop away the phone watermark at the bottom)
    pic="[0]crop=iw:ih*0.92:0:0,scale=1080*2:1920*2:force_original_aspect_ratio=increase,crop=2160:3840,zoompan=z='1+0.0012*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=$frames:s=1080x1920:fps=30[v0]"
  else
    # product photo on a white card, slow zoom
    pic="[0]scale=2000:2000:force_original_aspect_ratio=decrease,pad=2000:2000:(ow-iw)/2:(oh-ih)/2:white,zoompan=z='1+0.0010*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=$frames:s=960x960:fps=30[p];color=c=$BG:s=1080x1920:d=$dur:r=30[bg];[bg][p]overlay=60:560[v0]"
  fi
  ffmpeg -y -loglevel error -loop 1 -t "$dur" -i "$R/$img" -filter_complex "$pic;
   [v0]drawbox=x=0:y=150:w=iw:h=330:color=black@0.55:t=fill,
   drawtext=fontfile=$F:text='$l1':fontcolor=$GOLD:fontsize=78:x=(w-tw)/2:y=210:alpha='min(1,t/0.35)',
   drawtext=fontfile=$F:text='$l2':fontcolor=white:fontsize=56:x=(w-tw)/2:y=330:alpha='min(1,(t-0.25)/0.35)',
   fade=t=in:st=0:d=0.25,fade=t=out:st=$(python3 -c "print($dur-0.25)"):d=0.25,format=yuv420p[v]" \
   -map "[v]" -frames:v $frames -c:v libx264 -preset medium -crf 20 "seg5/$name.mp4"
}

photo 1 5-mukhi-5-hand.jpg                       3   '5 Mukhi Rudraksha'      'sirf Rs.1 mein!'   1
photo 2 ka-w-5mukhi.jpg                          3   'Nepal ka Original'      '5 Mukhi Rudraksha'
photo 3 5-mukhi-rudraksha-nepal-original-1.jpg   3   '1 piece ho ya 1008'     'Rate wahi - Rs.1 / piece'
photo 4 5-mukhi-rudraksha-nepal-original-2.jpg   3   'Maha Shivratri Offer'   'Valid - 6 March 2027 tak'
photo 5 5-mukhi-rudraksha-nepal-original-4.jpg   3   'Pehle aao, pehle pao'   'Shipping charge alag'

# end card
ffmpeg -y -loglevel error -f lavfi -i "color=c=$BG:s=1080x1920:d=3.5:r=30" -vf "
 drawtext=fontfile=$FS:text='Kanha ASA':fontcolor=$GOLD:fontsize=130:x=(w-tw)/2:y=620:alpha='min(1,t/0.4)',
 drawtext=fontfile=$F:text='5 Mukhi Rudraksha - Rs.1 / piece':fontcolor=white:fontsize=50:x=(w-tw)/2:y=800:alpha='min(1,(t-0.3)/0.4)',
 drawtext=fontfile=$F:text='Order - kanhaasa.com':fontcolor=$GOLD:fontsize=70:x=(w-tw)/2:y=1000:alpha='min(1,(t-0.6)/0.4)',
 drawtext=fontfile=$F:text='WhatsApp 91318 05622':fontcolor=white:fontsize=60:x=(w-tw)/2:y=1110:alpha='min(1,(t-0.9)/0.4)',
 drawtext=fontfile=$F:text='Prepaid only  |  Shipping extra':fontcolor=white@0.75:fontsize=40:x=(w-tw)/2:y=1260:alpha='min(1,(t-1.2)/0.4)',
 fade=t=in:st=0:d=0.25,format=yuv420p" -c:v libx264 -crf 20 seg5/6.mp4

printf "file '%s.mp4'\n" 1 2 3 4 5 6 > seg5/list.txt
ffmpeg -y -loglevel error -f concat -safe 0 -i seg5/list.txt \
  -f lavfi -i "sine=f=196:d=20,volume=0.05" -f lavfi -i "sine=f=294:d=20,volume=0.03" \
  -filter_complex "[1][2]amix=inputs=2,afade=t=in:d=1,afade=t=out:st=17:d=1.5[a]" \
  -map 0:v -map "[a]" -shortest -c:v copy -c:a aac -b:a 128k -movflags +faststart export/kanha-asa-5mukhi-rs1-ad.mp4
