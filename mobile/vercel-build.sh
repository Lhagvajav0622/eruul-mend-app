#!/usr/bin/env bash
# Vercel дээр Flutter вэб апп build хийх
set -euo pipefail
FLUTTER_DIR="${FLUTTER_DIR:-$PWD/.flutter-sdk}"
if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
export PATH="$FLUTTER_DIR/bin:$PATH"
flutter config --no-analytics >/dev/null
flutter --version
flutter pub get
flutter build web --release --no-tree-shake-icons --dart-define=API_URL="${API_URL:?API_URL хоосон байна}"
