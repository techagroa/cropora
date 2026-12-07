#!/usr/bin/env bash
set -eu

cd frontend

dart scripts/generate_firebase_options.dart
generated_env=0
env_backup=
if [ -n "${PLANT_DISEASE_API_URL:-}" ]; then
  if [ -f .env ]; then
    env_backup=$(mktemp)
    cp .env "$env_backup"
  fi
  printf 'PLANT_DISEASE_API_URL=%s\n' "$PLANT_DISEASE_API_URL" > .env
  generated_env=1
elif [ ! -f .env ]; then
  printf 'Missing required environment variable: PLANT_DISEASE_API_URL\n' >&2
  exit 1
fi

if [ "$generated_env" -eq 1 ]; then
  if [ -n "$env_backup" ]; then
    trap 'cp "$env_backup" .env; rm -f "$env_backup"' EXIT
  else
    trap 'rm -f .env' EXIT
  fi
fi

unset FIREBASE_WEB_API_KEY FIREBASE_WEB_APP_ID
unset FIREBASE_WEB_MESSAGING_SENDER_ID FIREBASE_WEB_PROJECT_ID
unset FIREBASE_WEB_AUTH_DOMAIN FIREBASE_WEB_STORAGE_BUCKET
unset FIREBASE_WEB_MEASUREMENT_ID
unset FIREBASE_ANDROID_API_KEY FIREBASE_ANDROID_APP_ID
unset FIREBASE_ANDROID_MESSAGING_SENDER_ID FIREBASE_ANDROID_PROJECT_ID
unset FIREBASE_ANDROID_STORAGE_BUCKET
unset FIREBASE_IOS_API_KEY FIREBASE_IOS_APP_ID
unset FIREBASE_IOS_MESSAGING_SENDER_ID FIREBASE_IOS_PROJECT_ID
unset FIREBASE_IOS_STORAGE_BUCKET FIREBASE_IOS_BUNDLE_ID

flutter pub get
flutter build web --release
