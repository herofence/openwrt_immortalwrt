#!/bin/bash
# 阶段二：feeds 安装完成后的补丁
# 执行时机：./scripts/feeds update -a && ./scripts/feeds install -a 之后
# 工作目录：OpenWrt 源码根目录
set -euo pipefail

# 0. 移除 Rust 包避免 LLVM 编译问题（编译错误修复）
echo "正在移除 Rust 相关包以避免 LLVM 编译问题..."
./scripts/feeds uninstall rust 2>/dev/null || true
if [ -f ".config" ]; then
    sed -i '/^CONFIG_PACKAGE_rust/d' .config
fi
echo "Rust 包已移除"

# 1. 修复 iStore 前端界面显示英文的问题（必须在 feeds update/install 之后执行）
# 注意：istore 是 feed，路径为 feeds/istore/...，不是 package/istore/...
ISTORE_I18N_MK="feeds/istore/luci/luci-app-store/src/Makefile"
[ -f "$ISTORE_I18N_MK" ] || { echo "ERROR: $ISTORE_I18N_MK not found" >&2; exit 1; }
sed -i 's|$(wildcard ${CURDIR}/po/$(lang)/\*.po)|$(wildcard ${CURDIR}/po/$(call LuciPoDir,$(lang))/*.po)|' "$ISTORE_I18N_MK"
sed -i 's|$(basename $(notdir $(po))).$(lang).lmo|$(basename $(notdir $(po))).$(firstword $(LUCI_LC_ALIAS.$(lang)) $(lang)).lmo|' "$ISTORE_I18N_MK"
grep -q 'LuciPoDir,$(lang)' "$ISTORE_I18N_MK" || { echo "ERROR: iStore i18n patch failed" >&2; exit 1; }

# 2. 清理 feeds 中与 package/community 同名或已被替换的包，避免同名包竞争
for pkg in \
    luci-theme-argon \
    luci-app-argon-config \
    luci-app-diskman \
    luci-app-easytier \
    luci-app-adguardhome \
    luci-app-lucky \
    luci-app-openclash; do
    rm -rf "feeds/luci/applications/$pkg" "feeds/luci/themes/$pkg"
    rm -f "package/feeds/luci/$pkg"
done
for pkg in lucky; do
    rm -rf "feeds/packages/net/$pkg" "feeds/packages/utils/$pkg"
    rm -f "package/feeds/packages/$pkg"
done
for mk in \
    package/community/luci-app-adguardhome/Makefile \
    package/community/lucky/Makefile \
    package/community/luci-app-lucky/Makefile; do
    [ -f "$mk" ] || { echo "ERROR: $mk not found" >&2; exit 1; }
done

# 3. 修改 feeds 中的时间格式（仅文本文件）
find feeds/luci/ \( -name '*.lua' -o -name '*.htm' -o -name '*.js' \) \
    -exec sed -i 's/os.date("%c")/os.date("%Y-%m-%d %H:%M:%S")/g' {} + 2>/dev/null || true

# 4. 修改默认 IP 与主机名（ImmortalWrt master 默认主机名为 ImmortalWrt，不是 OpenWrt）
CONFIG_GENERATE="package/base-files/files/bin/config_generate"
sed -i 's/192\.168\.1\.1/192.168.2.1/g' "$CONFIG_GENERATE"
sed -i "s/set system\.@system\[-1\]\.hostname='ImmortalWrt'/set system.@system[-1].hostname='herofence'/" "$CONFIG_GENERATE"
grep -q "hostname='herofence'" "$CONFIG_GENERATE" || { echo "ERROR: hostname patch failed" >&2; exit 1; }

# 同步 preinit/failsafe 阶段的默认 IP（与 config_generate 保持一致）
BASE_FILES_MK="package/base-files/Makefile"
if [ -f "$BASE_FILES_MK" ]; then
    sed -i 's/192\.168\.1\.1/192.168.2.1/g' "$BASE_FILES_MK"
fi

echo "diy-part2 执行完成"
