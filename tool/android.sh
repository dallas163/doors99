#!/usr/bin/env bash
set -eu
tmp=$(mktemp -d)
flutter create --no-pub --platforms android --org org.bip "$tmp/doors99"
test ! -d android
cp -R "$tmp/doors99/android" .
cd android/app
sed -i -E 's/minSdk = .*/minSdk = 24/;s/targetSdk = .*/targetSdk = 35/' build.gradle.kts
sed -i 's/android:label="doors99"/android:label="99 дверей"/;s/<activity$/<activity android:screenOrientation="portrait"/' src/main/AndroidManifest.xml
rm -f src/{profile,debug}/AndroidManifest.xml
grep -q portrait src/main/AndroidManifest.xml
grep -q 'targetSdk = 35' build.gradle.kts
mkdir -p src/main/res/raw
cp ../../assets/*.wav ../../assets/*.ogg src/main/res/raw/
cp ../../tool/MainActivity.kt src/main/kotlin/org/bip/doors99/
for icon in src/main/res/mipmap-*/ic_launcher.png; do cp ../../assets/icon.png "$icon"; done
sed -i 's/applicationId = "org.bip.doors99"/applicationId = "org.bip.doors99.fairytale"/' build.gradle.kts
grep -q 'applicationId = "org.bip.doors99.fairytale"' build.gradle.kts
sed -i 's/android:label="99 дверей"/android:label="99 комнат Артёма"/;s/android:name=".MainActivity"/android:name="org.bip.doors99.MainActivity"/' src/main/AndroidManifest.xml
