#!/bin/bash
set -euo pipefail

# 定义路径（argon 由 diy-part1.sh 放平到 package/community/luci-theme-argon）
ARGON_THEME_DIR="package/community/luci-theme-argon"
SOURCE_BG="${GITHUB_WORKSPACE:-$(cd "$(dirname "$0")/.." && pwd)}/background.jpg"
TARGET_BG="$ARGON_THEME_DIR/htdocs/luci-static/argon/background/background.jpg"

[ -s "$SOURCE_BG" ] || { echo "错误: 找不到背景图片 $SOURCE_BG" >&2; exit 1; }
[ -f "$ARGON_THEME_DIR/Makefile" ] || { echo "错误: 找不到 Argon 主题包 $ARGON_THEME_DIR" >&2; exit 1; }

mkdir -p "$(dirname "$TARGET_BG")"
echo "正在替换 Argon 主题背景图片..."
cp -f "$SOURCE_BG" "$TARGET_BG"
[ -s "$TARGET_BG" ] || { echo "错误: 背景图片替换失败!" >&2; exit 1; }
echo "背景图片替换成功: $TARGET_BG ($(du -h "$TARGET_BG" | awk '{print $1}'))"
