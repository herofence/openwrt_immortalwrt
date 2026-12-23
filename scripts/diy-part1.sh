#!/bin/bash
# 阶段一：下载第三方插件包并打不依赖 feeds 的基础补丁
# 执行时机：git clone 主源码之后、./scripts/feeds update -a 之前
# 工作目录：OpenWrt 源码根目录
set -euo pipefail

# 先克隆到临时目录，再按真正的 OpenWrt 包目录放平到 package/community/
# OpenWrt 只扫描 package/*/Makefile 与 package/feeds/*/*/Makefile，
# 像 vernesong/OpenClash/luci-app-openclash、gdy666/luci-app-lucky/{lucky,luci-app-lucky}
# 这类多包/子目录仓库必须放平，否则完全不会被编译
SRC_DIR="/tmp/immortalwrt-community-src"
rm -rf "$SRC_DIR"
mkdir -p "$SRC_DIR"
pushd "$SRC_DIR" >/dev/null
git clone --depth=1 https://github.com/jerrykuku/luci-theme-argon
git clone --depth=1 https://github.com/jerrykuku/luci-app-argon-config
git clone --depth=1 https://github.com/y9858/luci-theme-opentomcat
git clone --depth=1 https://github.com/lisaac/luci-app-diskman
git clone --depth=1 -b openwrt-18.06 https://github.com/tty228/luci-app-wechatpush
git clone --depth=1 https://github.com/ilxp/luci-app-ikoolproxy
git clone --depth=1 https://github.com/esirplayground/luci-app-poweroff
git clone --depth=1 https://github.com/Jason6111/luci-app-netdata
git clone --depth=1 https://github.com/pymumu/luci-app-smartdns
git clone --depth=1 https://github.com/vernesong/OpenClash.git
git clone --depth=1 https://github.com/kenzok78/luci-app-adguardhome.git
git clone --depth=1 https://github.com/EasyTier/luci-app-easytier
git clone --depth=1 https://github.com/gdy666/luci-app-lucky.git
popd >/dev/null

mkdir -p package/community
for pkg_dir in "$SRC_DIR"/*/ "$SRC_DIR"/*/*/; do
    [ -f "${pkg_dir}Makefile" ] || continue
    grep -q 'include \$(TOPDIR)/rules.mk' "${pkg_dir}Makefile" || continue
    pkg_name="$(basename "${pkg_dir%/}")"
    cp -a "${pkg_dir%/}" "package/community/${pkg_name}"
done
rm -rf "$SRC_DIR"

# 关键第三方包存在性校验（尽早失败，避免编译到一半才发现缺包）
for mk in \
    package/community/luci-theme-argon/Makefile \
    package/community/luci-app-adguardhome/Makefile \
    package/community/lucky/Makefile \
    package/community/luci-app-lucky/Makefile \
    package/community/luci-app-openclash/Makefile; do
    [ -f "$mk" ] || { echo "ERROR: $mk not found" >&2; exit 1; }
done

# 取消主题默认配置覆盖（仅处理文本文件，避免对二进制资源执行 sed）
find package/community/luci-theme-* -type f \
    \( -name '*.lua' -o -name '*.htm' -o -name '*.js' -o -name '*.css' \) \
    -exec sed -i '/set luci.main.mediaurlbase/d' {} + 2>/dev/null || true

# 修改本地时间格式（仅针对 autocore 的页面模板）
find package/ -path "*/autocore/files/*/index.htm" \
    -exec sed -i 's#os.date()#os.date("%Y-%m-%d %H:%M:%S") .. " " .. translate(os.date("%A"))#g' {} + 2>/dev/null || true

# 最大连接数修改为 65535（ImmortalWrt master 的 sysctl.conf 无旧注释串，直接追加）
SYSCTL_CONF="package/base-files/files/etc/sysctl.conf"
if [ -f "$SYSCTL_CONF" ]; then
    grep -q '^net.netfilter.nf_conntrack_max=' "$SYSCTL_CONF" || \
        echo 'net.netfilter.nf_conntrack_max=65535' >> "$SYSCTL_CONF"
fi

# 修改版本号展示：ImmortalWrt master 使用 %R 占位符，直接替换模板行，
# 避免 VERSION_SED_SCRIPT 再把它覆盖回上游 REVISION
date_version=$(date +"%y.%m.%d")
OPENWRT_RELEASE="package/base-files/files/etc/openwrt_release"
if [ -f "$OPENWRT_RELEASE" ]; then
    sed -i "s|^DISTRIB_REVISION='%R'|DISTRIB_REVISION='R${date_version} by herofence'|" "$OPENWRT_RELEASE"
    grep -q "R${date_version} by herofence" "$OPENWRT_RELEASE" || \
        { echo "ERROR: version patch failed" >&2; exit 1; }
fi

echo "diy-part1 执行完成"
