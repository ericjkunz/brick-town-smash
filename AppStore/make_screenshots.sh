#!/bin/zsh
# Remakes every App Store picture. Run it again whenever the game's look changes:
#   AppStore/make_screenshots.sh
# It needs Google Chrome. It plays the scenes in AppStore/scenes.js in a throwaway copy of the game
# (index.html itself is not changed), photographs them at Apple's sizes and adds the headlines.
set -e
cd "$(dirname "$0")/.."
work=$(mktemp -d); here=$PWD
cp index.html sw.js manifest.webmanifest icon-*.png $work/
python3 - $work/index.html AppStore/scenes.js ${SEED:-12345} <<'P'
import sys
p,scenes=sys.argv[1],open(sys.argv[2]).read();s=open(p).read()
def r(a,b):
    global s
    assert s.count(a)==1,"index.html changed; update make_screenshots.sh: "+a
    s=s.replace(a,b)
r('<script src="https://cdnjs.cloudflare.com','<script>/* same world every run */{let x=__SEED__;Math.random=()=>((x=Math.imul(x^x>>>15,x|1)+0x6D2B79F5|0)>>>0)/4294967296}</script>\n<script src="https://cdnjs.cloudflare.com')
s=s.replace("__SEED__",sys.argv[3] if len(sys.argv)>3 else "12345")
r("function frame(now){","let FREEZE=false;window.__freeze=v=>{FREEZE=v};\nfunction frame(now){")
r("if(garageOpen||setOpen||timesUp){padMenu(dt)","if(garageOpen||setOpen||timesUp||FREEZE){padMenu(dt)")
r("const isTouch=(","const isTouch=/[?&]shot=/.test(location.search)||(")
r("let coinCount=save.coins|0,","let coinCount=/[?&]shot=/.test(location.search)?1250:save.coins|0,")
s+="<script>\n"+scenes+"</script>\n"
open(p,'w').write(s)
P
swiftc -O AppStore/compose.swift -o $work/compose 2>/dev/null
port=8817; (cd $work && exec python3 -m http.server $port >/dev/null 2>&1) & server=$!
trap "kill $server 2>/dev/null" EXIT
sleep 1
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
shot() {  # <scene> <window size> <pixel scale> <name>
  "$chrome" --headless=new --user-data-dir=$work/chrome --no-first-run --hide-scrollbars --window-size=$2 \
    --force-device-scale-factor=$3 --enable-unsafe-swiftshader --virtual-time-budget=14000 \
    --screenshot=$work/$4-$1.png "http://localhost:$port/index.html?shot=$1&w=3000" >/dev/null 2>&1
}
for n in 1 2 3 4 5; do shot $n 956,440 3 iphone; shot $n 874,402 3 medium; shot $n 1376,1032 2 ipad; done

make_set() {   # <captured> <output folder> <width> <height>
  out="AppStore/screenshots/$2"; rm -rf "$out"; mkdir -p "$out"
  c() { $work/compose $work/$1-$2.png "$out/$3.jpg" $W $H $4 $5 "$6"; }
  W=$3 H=$4
  c $1 1 1-smash         ff7a59 d93a68 "Smash, crash|and ka-boom!"
  c $1 3 2-learn-letters 9a6bff 5a35c8 "Spell words|as you drive"
  c $1 4 3-dino-land     35b866 0f7a5a "Hatch some|baby dinos"
  c $1 2 4-garage        3d9bf0 2b50c0 "Pick a car,|paint it yours"
  c $1 5 5-snow          1fb59a 0b6f86 "Find baby animals|in every land"
}
make_set iphone "iPhone 6.9-inch" 2868 1320
make_set medium "iPhone 6.3-inch" 2622 1206
make_set ipad   "iPad 13-inch"    2752 2064
echo "Done: AppStore/screenshots"
