#!/usr/bin/env bash
set -euo pipefail
app=org.bip.doors99
adb shell svc wifi disable
adb shell svc data disable
adb install doors99.apk
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 0
launch(){
  adb shell am start -W -n "$app/.MainActivity"
}
tap(){
  for i in {1..8}; do
    adb shell uiautomator dump /sdcard/ui.xml >/dev/null || continue
    adb exec-out cat /sdcard/ui.xml > /tmp/doors-ui.xml
    if xy=$(python3 - "$1" <<'PY'
import re,sys,xml.etree.ElementTree as ET
for node in ET.parse('/tmp/doors-ui.xml').iter('node'):
    if sys.argv[1] in (node.get('content-desc'),node.get('text')):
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
