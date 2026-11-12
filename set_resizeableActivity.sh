#!/usr/bin/env bash

# 严格模式：遇到错误立即退出
set -e

# 检查参数
if [ "$#" -ne 2 ]; then
    echo "[-] 错误: 请提供输入和输出 APK 路径。"
    echo "[-] 用法: $0 <输入.apk> <输出.apk>"
    exit 1
fi

INPUT_APK="$1"
OUTPUT_APK="$2"

# 检查输入文件是否存在
if [ ! -f "$INPUT_APK" ]; then
    echo "[-] 错误: 输入文件 '$INPUT_APK' 不存在。"
    exit 1
fi

# 检查必要依赖
for cmd in java curl python3; do
    if ! command -v "$cmd" &> /dev/null; then
        echo "[-] 错误: 未找到必要命令 '$cmd'，请先安装。"
        exit 1
    fi
done

WORK_DIR=$(mktemp -d)
APKTOOL_JAR="$WORK_DIR/apktool.jar"
DECODE_DIR="$WORK_DIR/decoded"

trap 'rm -rf "$WORK_DIR"' EXIT

echo "[+] 正在获取 Apktool 最新版本下载链接..."
# 通过 GitHub API 获取最新 release 的 jar 下载直链
APKTOOL_URL=https://github.com/iBotPeaches/Apktool/releases/download/v3.0.3/apktool_3.0.3.jar

echo "[+] 正在下载 Apktool: $APKTOOL_URL"
curl -L -s -o "$APKTOOL_JAR" "$APKTOOL_URL"

echo "[+] 正在反编译 APK: $INPUT_APK"
java -jar "$APKTOOL_JAR" d -f "$INPUT_APK" -o "$DECODE_DIR"

MANIFEST_PATH="$DECODE_DIR/AndroidManifest.xml"
if [ ! -f "$MANIFEST_PATH" ]; then
    echo "[-] 错误: 未在解包目录中找到 AndroidManifest.xml"
    exit 1
fi

echo "[+] 正在修改 AndroidManifest.xml 以启用小窗/分屏支持 (resizeableActivity)..."
# 使用 Python 解析并安全修改 XML 属性
python3 resizeableActivity.py "$MANIFEST_PATH"

echo "[+] 正在重新打包 APK..."
# 使用 apktool 构建，不使用压缩优化节省时间
java -jar "$APKTOOL_JAR" b "$DECODE_DIR" -o "$WORK_DIR/unsigned.apk"

# 签名步骤
UNSIGNED_APK="$WORK_DIR/unsigned.apk"
SIGNED_APK="$WORK_DIR/signed.apk"

if command -v apksigner &> /dev/null; then
    echo "[+] 使用系统自带的 apksigner 进行签名..."
    # 生成一个临时的debug keystore用于签名
    KEYSTORE="$WORK_DIR/debug.keystore"
    keytool -genkey -v -keystore "$KEYSTORE" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -passwords pass:android -dname "CN=Android,O=Android,C=US" 2>/dev/null || \
    keytool -genkey -v -keystore "$KEYSTORE" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=Android,O=Android,C=US"

    apksigner sign --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android "$UNSIGNED_APK"
    cp "$UNSIGNED_APK" "$SIGNED_APK"
else
    echo "[+] 未找到 apksigner，使用 apktool 内置或尝试直接输出（注意：未签名 APK 无法直接安装）..."
    cp "$UNSIGNED_APK" "$SIGNED_APK"
fi

# 移动到目标输出路径
mkdir -p "$(dirname "$OUTPUT_APK")"
cp "$SIGNED_APK" "$OUTPUT_APK"

echo "[✔] 处理完成！修改后的 APK 已保存至: $OUTPUT_APK"