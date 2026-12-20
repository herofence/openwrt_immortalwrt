#!/bin/bash
# 预置 OpenClash 内核到固件
#
# 由 .github/workflows/X86_64-OpenWrt.yml 调用：
#   $GITHUB_WORKSPACE/scripts/preset-clash-core.sh $CLASH_KERNEL
# 参数 $1 为架构（如 amd64），脚本在 OpenWrt 源码根目录执行。
#
# 内核写入 files/etc/openclash/core/clash_meta，
# 打包后对应固件中的 /etc/openclash/core/clash_meta。
#
# 内核类型由环境变量 CLASH_CORE_TYPE 选择：
#   meta  - Mihomo / Meta 内核（默认，来源 master/meta）
#   smart - OpenClash 智能内核（来源 master/smart）
# 两者在 OpenClash 中都对应 clash_meta 这一个文件，只能二选一。

set -eo pipefail

ARCH="${1:-amd64}"
CORE_TYPE="${CLASH_CORE_TYPE:-meta}"

case "$CORE_TYPE" in
    meta|smart) ;;
    *)
        echo "ERROR: CLASH_CORE_TYPE must be 'meta' or 'smart', got: $CORE_TYPE" >&2
        exit 1
        ;;
esac

CORE_DIR="files/etc/openclash/core"
CORE_FILE="$CORE_DIR/clash_meta"

# 官方内核仓库：core 分支下 master/<meta|smart>/clash-linux-<arch>.tar.gz
CORE_URL="https://raw.githubusercontent.com/vernesong/OpenClash/core/master/${CORE_TYPE}/clash-linux-${ARCH}.tar.gz"

echo ">>> OpenClash core: type=${CORE_TYPE}, arch=${ARCH}"
echo ">>> URL: ${CORE_URL}"

mkdir -p "$CORE_DIR"

# tar.gz 包内是名为 clash 的可执行文件，解压到 stdout 后写入 clash_meta
wget -qO- "$CORE_URL" | tar xOzf - > "$CORE_FILE"

[ -s "$CORE_FILE" ] || { echo "ERROR: downloaded core is empty" >&2; exit 1; }

chmod 4755 "$CORE_FILE"
echo ">>> Installed ${CORE_FILE} ($(du -h "$CORE_FILE" | awk '{print $1}'))"
