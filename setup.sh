#!/usr/bin/env bash
# Generates the platform folders and patches them. Works on Linux and macOS.
set -e

flutter create --platforms=android,ios --project-name site_containers --org com.example .

# Android: internet permission + allow http sites
M=android/app/src/main/AndroidManifest.xml
if ! grep -q 'android.permission.INTERNET' "$M"; then
  perl -0pi -e 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application android:usesCleartextTraffic="true"#' "$M"
fi

flutter pub get

# Patch plugin for newer Android Gradle Plugin
find "${PUB_CACHE:-$HOME/.pub-cache}" -path '*flutter_inappwebview_android*/android/build.gradle' \
  -exec perl -pi -e 's/proguard-android\.txt/proguard-android-optimize.txt/g' {} +

echo "Setup done."
