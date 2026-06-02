#!/usr/bin/env bash

APKSIGNER=./signer.jar
SIGNER_URL=https://github.com/patrickfav/uber-apk-signer/releases/download/v1.3.0/uber-apk-signer-1.3.0.jar

curl -L "$SIGNER_URL" -o "$APKSIGNER"

if [ -n "$KEYSTORE_BASE64" ]; then
    echo "$KEYSTORE_BASE64" | base64 -d > ./keystore.jks
fi

java -jar "$APKSIGNER" --ksAlias "$KS_ALIAS" \
    --ks ./keystore.jks --ksKeyPass "$KEY_PASSWORD" \
    --ksPass "$KEYSTORE_PASSWORD" -a "$1" --out "$2" \
    --allowResign