#!/bin/bash

set -euo pipefail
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

for mk in \
    package/community/luci-theme-argon/Makefile \
    package/community/luci-app-adguardhome/Makefile \
    package/community/lucky/Makefile \
    package/community/luci-app-lucky/Makefile \
    package/community/luci-app-openclash/Makefile; do
    [ -f "$mk" ] || { echo "ERROR: $mk not found" >&2; exit 1; }
done

# 最大连接数修改为 65535（ImmortalWrt master 的 sysctl.conf 无旧注释串，直接追加）
SYSCTL_CONF="package/base-files/files/etc/sysctl.conf"
if [ -f "$SYSCTL_CONF" ]; then
    grep -q '^net.netfilter.nf_conntrack_max=' "$SYSCTL_CONF" || \
        echo 'net.netfilter.nf_conntrack_max=65535' >> "$SYSCTL_CONF"
fi

date_version=$(date +"%y.%m.%d")
OPENWRT_RELEASE="package/base-files/files/etc/openwrt_release"
if [ -f "$OPENWRT_RELEASE" ]; then
    sed -i "s|^DISTRIB_REVISION='%R'|DISTRIB_REVISION='R${date_version} by herofence'|" "$OPENWRT_RELEASE"
    grep -q "R${date_version} by herofence" "$OPENWRT_RELEASE" || \
        { echo "ERROR: version patch failed" >&2; exit 1; }
fi

echo "diy-part1 执行完成"
