#!/usr/bin/env bash
set -e
bash setup.sh
open -a Simulator
echo "Waiting for a booted simulator..."
until xcrun simctl list devices booted | grep -q Booted; do sleep 2; done
flutter run
