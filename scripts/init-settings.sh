#!/bin/sh

# LuCI 首次启动初始化：固定中文界面与 argon 主题。
# 与 files/etc/uci-defaults/99-init-settings 保持一致，可手动执行用于排障。
# 升级保留配置时，不覆盖用户已显式选择的语言或主题。

# 语言：仅在未设置或为 auto 时写入
case "$(uci -q get luci.main.lang)" in
    ""|auto)
        uci set luci.main.lang='zh_cn'
        ;;
esac

# 主题：luci-base 默认值为 /luci-static/bootstrap，需显式改为 argon。
# 用户已选其它主题时不覆盖。
case "$(uci -q get luci.main.mediaurlbase)" in
    ""|/luci-static/bootstrap)
        uci set luci.main.mediaurlbase='/luci-static/argon'
        ;;
esac

uci commit luci

# Disable IPV6 ula prefix
# sed -i 's/^[^#].*option ula/#&/' /etc/config/network

# Check file system during boot
# uci set fstab.@global[0].check_fs=1
# uci commit fstab

exit 0
