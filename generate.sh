#!/bin/bash
# Usage: ./generate.sh apk [dev|staging|prod]
set -e

BUILD_TARGET=$1
ENVIRONMENT=${2:-staging}

if [[ "$BUILD_TARGET" != "apk" ]]; then
    echo "Usage: ./generate.sh apk [dev|staging|prod]"
    exit 1
fi

if [[ "$ENVIRONMENT" != "dev" && "$ENVIRONMENT" != "staging" && "$ENVIRONMENT" != "prod" ]]; then
    echo "Invalid environment. Allowed values are: dev, staging and prod"
    exit 1
fi

cd "$(dirname "$0")"

FORMATTED_ENVIRONMENT=$(echo "$ENVIRONMENT" | tr '[:lower:]' '[:upper:]')
APK_NAME="Android-[$FORMATTED_ENVIRONMENT].apk"

flutter clean
flutter pub get
dart run build_runner build

echo "Building for $ENVIRONMENT"
flutter build apk --release -t "lib/env/main_$ENVIRONMENT.dart"
mv build/app/outputs/flutter-apk/app-release.apk "$APK_NAME"

echo "Done: $APK_NAME"
