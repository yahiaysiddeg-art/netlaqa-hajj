#!/usr/bin/env bash
set -euo pipefail

# Interactive script to create the official Google Play upload keystore.
# Run this on your own secure machine and keep a safe backup of upload-keystore.jks.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
KEYSTORE_PATH="$PROJECT_ROOT/android/upload-keystore.jks"
PROPS_PATH="$PROJECT_ROOT/android/key.properties"

if [[ -f "$KEYSTORE_PATH" ]]; then
  echo "Keystore already exists at: $KEYSTORE_PATH"
  exit 1
fi

echo "Creating Google Play upload keystore for Netlaqa fi Al-Hajj (com.netlaqa.netlaqa_hajj)..."
keytool -genkey -v \
  -keystore "$KEYSTORE_PATH" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload \
  -dname "CN=Yahya Siddig Bakhit Abusara, O=Netlaqa fi Al-Hajj, C=SD"

read -r -s -p "Re-enter the storePassword you just chose (to write android/key.properties): " STORE_PASS
echo
read -r -s -p "Re-enter the keyPassword (press Enter if same as storePassword): " KEY_PASS
echo
KEY_PASS="${KEY_PASS:-$STORE_PASS}"

cat > "$PROPS_PATH" <<EOF
storePassword=$STORE_PASS
keyPassword=$KEY_PASS
keyAlias=upload
storeFile=../upload-keystore.jks
EOF

chmod 600 "$PROPS_PATH"
echo "Done! Saved:"
echo "  - $KEYSTORE_PATH"
echo "  - $PROPS_PATH"
echo "IMPORTANT: Back up both files offline and NEVER commit them to Git."
