#!/bin/bash

# Set default theme to luci-theme-argon on first install only.
# Do not override the user's theme on upgrades that preserve config.
if [ ! -f /etc/config/luci ] || [ -z "$(uci -q get luci.main.mediaurlbase)" ]; then
    uci set luci.main.mediaurlbase='/luci-static/argon'
    uci commit luci
fi

# Disable IPV6 ula prefix
# sed -i 's/^[^#].*option ula/#&/' /etc/config/network

# Check file system during boot
# uci set fstab.@global[0].check_fs=1
# uci commit fstab

exit 0
