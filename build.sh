#!/usr/bin/env bash

BASE_APK=./base.apk
CONFIG_APK=./config_arm64.apk

HACHIMI_URL=https://github.com/kairusds/Hachimi-Edge/releases/latest/download/libmain-arm64-v8a.so


export HACHIMI_SO=./hachimi.so


curl -L "$BASE_APK_URL" -o "$BASE_APK"
curl -L "$CONFIG_APK_URL" -o "$CONFIG_APK"
curl -L "$HACHIME_URL" -o "$HACHIMI_SO"


./dev_nr.sh "$BASE_APK" "$CONFIG_APK"