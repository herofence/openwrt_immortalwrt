# ImmortalWrt x86_64 自定义固件自动构建

基于 [ImmortalWrt](https://github.com/immortalwrt/immortalwrt) master 分支，通过 GitHub Actions 自动编译 x86_64 通用固件。

## 构建版本

| 工作流 | 配置文件 | 触发方式 | 差异 |
|---|---|---|---|
| `immortalwrt_x86_64` | `configs/X86.config` | 每周四 05:00（北京时间）+ 手动 | 含 Docker 管理（luci-app-dockerman） |
| `immortalwrt_x86_no_docker` | `configs/x86_no_docker.config` | 仅手动 | 不含 Docker，适合小容量/不需要容器的设备 |

## 默认设置

- 管理地址：`192.168.2.1`
- 默认密码：`password`
- 主机名：`herofence`
- 默认主题：Argon（中文界面，`files/etc/uci-defaults/99-init-settings` 仅在未设置或为默认主题时写入，保留配置升级不覆盖用户选择）
- 固件分区：kernel 64MB / rootfs 2048MB，含 squashfs + ext4 + gz 镜像
- 已预置 OpenClash Meta 内核（`/etc/openclash/core/clash_meta`，可通过 `CLASH_CORE_TYPE=smart` 切换为智能内核）
- 已内置 HP LaserJet 1020 固件（`/etc/sihp1020.dl`）与 USB 打印热插拔脚本

## 本地/手动构建

1. 在 Actions 页面选择对应工作流，点击 `Run workflow`。
2. 固件编译完成后会自动上传为 Artifact，并发布到 Releases。

构建流程顺序（`scripts/`）：

1. `diy-part1.sh`：克隆第三方包到 `package/community` 并放平多包子目录，打 sysctl / 版本号等基础补丁（在 `feeds update` 之前）。
2. `./scripts/feeds update -a && ./scripts/feeds install -a`：加载官方及 istore / nas / nas_luci feeds。
3. `theme-setting.sh`：替换 Argon 主题背景图。
4. `preset-clash-core.sh`：下载并校验 OpenClash 内核。
5. `diy-part2.sh`：修复 iStore 中文显示、清理 feeds 同名包、修改默认 IP/主机名（在 `feeds install` 之后）。

## 使用提醒

- 固件同时包含 OpenClash 与 AdGuardHome，两者都涉及 DNS 劫持，**建议只启用其中一个作为主 DNS 处理方**，避免 DNS 泄露或分流异常。
- 升级时若选择保留配置，通过 `99-init-settings` 不会覆盖已选语言与主题。
- 本仓库仅供家庭网络技术学习与自有设备使用，请遵守当地法律法规。

## 致谢

借鉴以下源码，感谢：<br>
https://github.com/immortalwrt/immortalwrt<br>
https://github.com/DHDAXCW/OpenWRT_x86_x64<br>
https://github.com/vernesong/OpenClash<br>
https://github.com/lisaac/luci-app-dockerman<br>
https://github.com/XiaoBinin/Actions-immortalwrt<br>
https://github.com/huanyifan/openwrt-autobuild<br>
https://github.com/RNGCHEER/nanopim4-immortalwrt<br>
