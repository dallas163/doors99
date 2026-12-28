#!/usr/bin/env bash
set -exuo pipefail
app=org.bip.doors99.starlight
# Only the disposable API 26 Google APIs emulator uses these commands.
adb root
adb wait-for-device
adb shell settings put global airplane_mode_on 1
adb shell am broadcast -a android.intent.action.AIRPLANE_MODE --ez state true || true
for i in {1..8}; do
  adb shell svc wifi disable || true
  adb shell svc data disable || true
  if [ "$i" = 2 ] || [ "$i" = 5 ]; then
    adb shell ip link show
    adb shell 'for path in /sys/class/net/eth* /sys/class/net/wlan* /sys/class/net/rmnet* /sys/class/net/radio*; do if [ -e "$path" ]; then ip link set dev "${path##*/}" down; fi; done' || true
    adb shell dumpsys connectivity | grep -E 'NetworkAgentInfo|Active default network' | head -15 || true
  fi
  sleep 3
  adb shell dumpsys connectivity > /tmp/net.txt
  if grep -Fq 'Active default network: none' /tmp/net.txt; then break; fi
  grep -i 'Active default network' /tmp/net.txt || head -25 /tmp/net.txt
done
grep -F 'Active default network: none' /tmp/net.txt
adb wait-for-device
grep -F "Active default network: none" <(adb shell dumpsys connectivity)
adb shell wm size 720x1280
adb shell wm density 320
adb logcat -v brief -s flutter AndroidRuntime ActivityManager DEBUG > /tmp/doors-log.txt &
trap 'tail -65 /tmp/doors-log.txt' EXIT
adb install doors99.apk
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 0
launch(){
  timeout 35s adb shell am start -W -n "$app/org.bip.doors99.MainActivity" || timeout 20s adb shell monkey -p "$app" 1
  sleep 3
  timeout 10s adb shell pidof "$app" || { timeout 10s adb logcat -d -t 200; exit 1; }
}
tap(){
  for i in {1..8}; do
    adb shell rm -f /sdcard/ui.xml
    timeout 18s adb shell uiautomator dump /sdcard/ui.xml >/dev/null || sleep 1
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
sleep 5
tap Играть
tap 'Продолжить • 1'
tap 8
sleep 3
adb shell input keyevent KEYCODE_HOME
sleep 2
launch
tap 'Дверь 2'
adb shell input keyevent KEYCODE_HOME
sleep 2
adb shell am force-stop "$app"
launch
sleep 5
tap 'Дверь 2'

adb shell dumpsys connectivity > /tmp/net.txt
grep -F "Active default network: none" /tmp/net.txt
