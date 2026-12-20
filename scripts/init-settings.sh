#!/bin/sh

# LuCI 首次启动初始化：固定中文界面与 argon 主题。
# 与 scripts/init-settings.sh 保持一致，可手动执行用于排障。
# 升级保留配置时，不覆盖用户已显式选择的语言或主题。

# 语言：仅在未设置或为 auto 时写入
case "$(uci -q get luci.main.lang)" in
    ""|auto)
        uci set luci.main.lang='zh_cn'
        ;;
esac

# 主题：首次安装或该项为空时写入 argon
if [ ! -f /etc/config/luci ] || [ -z "$(uci -q get luci.main.mediaurlbase)" ]; then
    uci set luci.main.mediaurlbase='/luci-static/argon'
fi

uci commit luci

# Disable IPV6 ula prefix
# sed -i 's/^[^#].*option ula/#&/' /etc/config/network

# Check file system during boot
# uci set fstab.@global[0].check_fs=1
# uci commit fstab

exit 0
