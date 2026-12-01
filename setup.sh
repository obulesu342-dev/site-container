#!/usr/bin/env bash
# Run once after unzipping: generates the Android folder and prepares the manifest.
set -e
flutter create --platforms=android --project-name site_containers --org com.example .
M=android/app/src/main/AndroidManifest.xml
if ! grep -q 'android.permission.INTERNET' "$M"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application android:usesCleartextTraffic="true"#' "$M"
fi
flutter pub get

# Patch plugin for newer Android Gradle Plugin
find "${PUB_CACHE:-$HOME/.pub-cache}" -path '*flutter_inappwebview_android*/android/build.gradle' \
  -exec sed -i 's/proguard-android\.txt/proguard-android-optimize.txt/g' {} +
  
echo "Done. Build with: flutter build apk --release"
