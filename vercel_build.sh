#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="/tmp/flutter"
if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  if command -v xz >/dev/null 2>&1 && command -v tar >/dev/null 2>&1; then
    echo "Installing Flutter 3.24.5 via official Linux release archive..."
    curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.24.5-stable.tar.xz" -o /tmp/flutter.tar.xz
    tar -xf /tmp/flutter.tar.xz -C /tmp
    rm -f /tmp/flutter.tar.xz
  else
    echo "Installing Flutter 3.24.5 via shallow git clone..."
    git clone https://github.com/flutter/flutter.git --depth 1 -b 3.24.5 "$FLUTTER_DIR"
  fi
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
git config --global --add safe.directory "$FLUTTER_DIR" || true

flutter config --no-analytics --enable-web
flutter pub get
flutter build web --release
