#!/usr/bin/env bash
set -exuo pipefail
app=org.bip.doors99.islands
adb shell settings put global airplane_mode_on 1
adb shell am broadcast -a android.intent.action.AIRPLANE_MODE --ez state true || adb emu gsm data off
adb shell svc wifi disable || echo "Проверка состояния сети ниже"
adb shell svc data disable || adb emu gsm data off
sleep 4
adb shell dumpsys connectivity > /tmp/net.txt
grep -i 'Active default network' /tmp/net.txt || head -25 /tmp/net.txt
if grep -Eiq 'Active default network: [0-9]+' /tmp/net.txt; then exit 1; fi
adb install doors99.apk
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 0
launch(){
  adb shell am start -W -n "$app/org.bip.doors99.MainActivity" || adb shell monkey -p "$app" 1
  sleep 3
  adb shell pidof "$app" || { adb logcat -d -t 200; exit 1; }
}
tap(){
  for i in {1..8}; do
    adb shell uiautomator dump /sdcard/ui.xml >/dev/null || sleep 1
    adb shell test -f /sdcard/ui.xml || continue
    adb exec-out cat /sdcard/ui.xml > /tmp/doors-ui.xml
    if xy=$(python3 - "$1" <<'PY'
import re,sys,xml.etree.ElementTree as ET
for node in ET.parse('/tmp/doors-ui.xml').iter('node'):
    if any(sys.argv[1] in (node.get(key) or '').strip().splitlines() for key in ['content-desc','text']):
        x,y,X,Y=map(int,re.findall('[0-9]+',node.get('bounds')))
        print((x+X)//2,(y+Y)//2)
        break
else: sys.exit(1)
PY
    ); then
      adb shell input tap $xy
      return 0
    fi
    sleep 1
  done
  cat /tmp/doors-ui.xml
  exit 1
}
launch
tap Играть
tap 'Продолжить • 1'
tap 8
sleep 3
adb shell am force-stop "$app"
launch
tap Играть
tap 'Продолжить • 2'
tap 'Дверь 2'
