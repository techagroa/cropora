#!/usr/bin/env bash
set -eu

cd frontend

if [ -z "${FIREBASE_OPTIONS:-}" ]; then
  printf '%s\n' "FIREBASE_OPTIONS must contain the generated firebase_options.dart source." >&2
  exit 1
fi

printf '%s' "$FIREBASE_OPTIONS" > lib/firebase_options.dart
unset FIREBASE_OPTIONS

flutter pub get
flutter build web --release
