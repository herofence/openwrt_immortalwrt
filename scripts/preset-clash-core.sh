#!/bin/bash
# 预置 OpenClash 内核到固件
#
# 由 .github/workflows/X86_64_openwrt.yml / X86_no_docker.yml 调用：
#   $GITHUB_WORKSPACE/scripts/preset-clash-core.sh amd64
# 参数 $1 为架构（如 amd64），脚本在 OpenWrt 源码根目录执行。
#
# 内核写入 files/etc/openclash/core/clash_meta，
# 打包后对应固件中的 /etc/openclash/core/clash_meta。
#
# 内核类型由环境变量 CLASH_CORE_TYPE 选择：
#   meta  - Mihomo / Meta 内核（默认，来源 master/meta）
#   smart - OpenClash 智能内核（来源 master/smart）
# 两者在 OpenClash 中都对应 clash_meta 这一个文件，只能二选一。

set -euo pipefail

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
ARCHIVE_NAME="clash-linux-${ARCH}.tar.gz"

# 官方内核仓库：core 分支下 master/<meta|smart>/clash-linux-<arch>.tar.gz
BASE_URL="https://raw.githubusercontent.com/vernesong/OpenClash/core/master/${CORE_TYPE}"
CORE_URL="${BASE_URL}/${ARCHIVE_NAME}"
CHECKSUM_URL="${BASE_URL}/checksums.txt"

echo ">>> OpenClash core: type=${CORE_TYPE}, arch=${ARCH}"
echo ">>> URL: ${CORE_URL}"

TMP_TAR="$(mktemp)"
trap 'rm -f "$TMP_TAR" "${CORE_FILE}.tmp"' EXIT

# 下载并按官方 checksums.txt 校验（避免网络错误写入损坏内核）
wget -qO "$TMP_TAR" "$CORE_URL"
EXPECTED_SHA="$(wget -qO- "$CHECKSUM_URL" | awk -v name="./${ARCHIVE_NAME}" '$2 == name {print $1; exit}')"
[ -n "$EXPECTED_SHA" ] || { echo "ERROR: checksum not found for ${ARCHIVE_NAME}" >&2; exit 1; }
echo "${EXPECTED_SHA}  ${TMP_TAR}" | sha256sum -c -

mkdir -p "$CORE_DIR"
# tar.gz 包内是名为 clash 的可执行文件，解压到临时文件后原子落盘
tar xOzf "$TMP_TAR" > "${CORE_FILE}.tmp"
[ -s "${CORE_FILE}.tmp" ] || { echo "ERROR: downloaded core is empty" >&2; exit 1; }

# 不使用 SUID（4755），避免内核解析不可信流量时的本地提权面
chmod 755 "${CORE_FILE}.tmp"
mv -f "${CORE_FILE}.tmp" "$CORE_FILE"
echo ">>> Installed ${CORE_FILE} ($(du -h "$CORE_FILE" | awk '{print $1}'))"
