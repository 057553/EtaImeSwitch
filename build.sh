#!/bin/sh
# 构建 EtaImeSwitch.apk（apktool 工程，无需 Gradle / Android SDK）
set -e

cd "$(dirname "$0")"

APKTOOL=${APKTOOL:-apktool}
APKSIGNER=${APKSIGNER:-apksigner}
KEYTOOL=${KEYTOOL:-keytool}

KS=${KS:-keystore.jks}
KS_ALIAS=${KS_ALIAS:-etaimeswitch}
KS_PASS=${KS_PASS:-etaimeswitch}
KEY_PASS=${KEY_PASS:-$KS_PASS}

mkdir -p dist

if [ ! -f "$KS" ]; then
    echo "==> 未找到 $KS，生成自签名密钥库（alias=$KS_ALIAS）"
    "$KEYTOOL" -genkeypair -keystore "$KS" -alias "$KS_ALIAS" \
        -keyalg RSA -keysize 2048 -validity 10950 \
        -storepass "$KS_PASS" -keypass "$KEY_PASS" \
        -dname "CN=EtaImeSwitch, OU=mod, O=mod, L=na, ST=na, C=CN" >/dev/null 2>&1
fi

rm -rf build
echo "==> 编译 smali + 资源"
"$APKTOOL" b . -o dist/EtaImeSwitch-unsigned.apk -f >/tmp/etaimeswitch-apktool.log 2>&1 || {
    tail -30 /tmp/etaimeswitch-apktool.log
    exit 1
}

echo "==> 签名"
"$APKSIGNER" sign \
    --ks "$KS" --ks-key-alias "$KS_ALIAS" \
    --ks-pass "pass:$KS_PASS" --key-pass "pass:$KEY_PASS" \
    --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
    --out dist/EtaImeSwitch.apk dist/EtaImeSwitch-unsigned.apk

rm -f dist/EtaImeSwitch-unsigned.apk
rm -rf build

echo "==> 完成：dist/EtaImeSwitch.apk"
