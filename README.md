# Site Containers (Flutter)

Add sites, tap to open in an in-app WebView, each with its own isolated session.

## Build the APK

Option A, locally (needs Flutter SDK + Android SDK):
    ./setup.sh
    flutter build apk --release
APK: build/app/outputs/flutter-apk/app-release.apk

Option B, no local setup: push this folder to GitHub. The Actions workflow
builds the APK; download it from the run's Artifacts.

## Usage
- "Add site": name + URL. Toggle "Separate session" for isolated logins.
- Tap a site to open. Back button navigates back, then exits to the home grid.
- Long-press a site to edit or delete it.

## How isolation works
flutter_inappwebview shares one cookie jar. When you open an isolated site the
app clears the jar, restores that site's saved cookies, and saves them again
when you leave. Cookies only (not localStorage/IndexedDB). For fully separate
storage you would need native Android WebView Profiles (androidx.webkit).
