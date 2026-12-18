#!/usr/bin/env bash
#
# 把 bundle 好的 .app 打成 DMG（统一走 design/tools/dmg/make-dmg.sh）。
#
# 首选 appdmg（本地固定依赖，出背景图与图标位置），失败降级原生 hdiutil
# （默认窗口布局，无背景图）。.app 必须先 bundle 好（npm run app:bundle）——
# 本脚本不编译、不签名。
#
# 用法：
#   npm run app:bundle && npm run dmg
#   ./scripts/build-dmg.sh            # 正常打包
#   ./scripts/build-dmg.sh --raw      # 跳过 appdmg，直接 hdiutil（无背景图）

set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
cd "$ROOT"

APP_DIR="src-tauri/target/release/bundle/macos"
APP_NAME="Dreamanual 密码管理.app"
APP_PATH="$APP_DIR/$APP_NAME"
DMG_DIR="src-tauri/target/release/bundle/dmg"
DMG_OUT="$DMG_DIR/Dreamanual 密码管理.dmg"
CONFIG="assets/dmg/dmg_config.json"

RAW=0
for arg in "$@"; do
    case "$arg" in
        --raw) RAW=1 ;;
        *) echo "未知参数: $arg"; exit 2 ;;
    esac
done

if [ ! -d "$APP_PATH" ]; then
    echo "找不到构建产物：$APP_PATH"
    echo "先构建：npm run app:bundle（或 npm run app:release 前半段）"
    exit 1
fi

mkdir -p "$DMG_DIR"
if [ "$RAW" -eq 1 ]; then
    ../../design/tools/dmg/make-dmg.sh --raw "$CONFIG" "$DMG_OUT"
else
    ../../design/tools/dmg/make-dmg.sh "$CONFIG" "$DMG_OUT"
fi
