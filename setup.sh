#!/usr/bin/env bash
# Run once after unzipping: generates the Android folder and prepares the manifest.
set -e
flutter create --platforms=android --project-name site_containers --org com.example .
M=android/app/src/main/AndroidManifest.xml
if ! grep -q 'android.permission.INTERNET' "$M"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application android:usesCleartextTraffic="true"#' "$M"
fi
flutter pub get
echo "Done. Build with: flutter build apk --release"
