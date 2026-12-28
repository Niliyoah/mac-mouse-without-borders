# 无界鼠标 · macOS

用 Windows 电脑上的鼠标和键盘控制 Mac。这个非官方菜单栏客户端适配 PowerToys 的 Mouse Without Borders（无界鼠标）模块，日常连接只需 Windows 设备名称和安全密钥。

## 兼容范围

| 环境或功能 | 验证情况 |
| --- | --- |
| PowerToys v0.102.3290.0 → Apple Silicon Mac | 已实机验证连接、键盘输入和鼠标操作。多条连接收到同一个事件时只执行一次，保留正常双击和按键重复。 |
| PowerToys [v0.103.3551](https://github.com/microsoft/PowerToys/releases/tag/v0.103.3551) | 不兼容。该版本使用新的 [AuthenticatedStream 通信方式](https://github.com/microsoft/PowerToys/blob/v0.103.3551/src/modules/MouseWithoutBorders/App/Class/SocketStuff.cs)。 |
| Mac 控制 Windows、剪贴板同步和文件传输 | 保留上游功能，未完整实机验证。 |

其他 PowerToys 版本和 Intel Mac 尚未验证。上表中的实机结果来自更名前的同一套连接和键鼠处理代码。

## 构建和安装

需要 macOS 13 或更高版本、支持 Swift 6 的 Xcode 或 Command Line Tools，以及可用的 Apple Development 签名身份。建议在本机长期使用同一张证书。

首次在本地 Git 仓库构建时运行以下命令。

```sh
./scripts/configure-signing.sh
./scripts/build.sh
open dist
```

退出旧版，将 `dist/无界鼠标.app` 拖入「应用程序」并打开。点菜单栏的鼠标图标即可展开设置。应用没有常驻主窗口。

### 固定本机签名

- 配置脚本仅在有唯一有效的 Apple Development 身份时自动选用。若有多个身份，运行 `security find-identity -v -p codesigning` 查看列表，再运行 `./scripts/configure-signing.sh <证书指纹>` 指定完整的 40 位指纹。
- 指纹保存在当前仓库的本地 Git 配置 `mwb.signingIdentity` 中，私钥由 macOS 钥匙串管理。后续更新直接运行 `./scripts/build.sh`。重新克隆仓库后需要再次配置。
- 构建脚本会检查证书可用性，签名后验证证书和应用标识符。证书不可用或配置冲突时，构建会停止。证书续期后请先核对新证书再重新配置。
- 从临时签名切换到开发者签名时，macOS 可能再次请求辅助功能、输入监控或钥匙串访问授权。后续版本保持签名身份与应用标识符一致，有助于系统沿用授权。
- 在没有配置固定身份的副本中，仍可通过 `SIGN_IDENTITY=- ./scripts/build.sh` 临时试用。临时签名可能导致后续更新反复请求授权，不建议用于日常安装。

## 第一次连接

1. 在 Windows 打开 PowerToys 的「无界鼠标」，启用模块，查看设备名称和安全密钥。
2. 在 Mac 的「基础设置」中填写这两项，点击「连接」。默认主端口为 TCP 15101，剪贴板通道默认使用 TCP 15100。
3. 按 macOS 提示允许本地网络和辅助功能权限。若要从 Mac 反向控制 Windows，还需检查输入监控权限。修改权限后完全退出应用并重新打开。
4. 在 Windows 的设备布局中摆好两台电脑，将指针移过相邻屏幕边缘，在 Mac 上试一次单击和键盘输入。

如果设备名称解析失败，可在同一输入框填入 Windows 的局域网 IP。客户端依次尝试系统名称解析、`.local` 和 Windows 工作站名称查询。修改过默认端口时，可在高级设置中指定端口。

## 记住密钥和自动连接

在「基础设置 → 与 Windows 配对」中开启「记住安全密钥」和「启动后自动连接」，输入密钥并点「连接」。看到「安全密钥已存入本机钥匙串」后，下次打开应用就会连接同一台设备。

- 点击输入框旁的眼睛核对密钥，再点一次即可隐藏。显示 15 秒、收起面板、切换页签或连接时，密钥会自动隐藏。
- 只保存最近一次通过认证的设备和密钥。设备名称或端口改变后需重新配对。输错密钥或对端离线时，应用会保留之前的配对记录，直到被成功配对的新密钥替换或手动删除。
- 只关闭「启动后自动连接」会保留自动填充。关闭「记住安全密钥」会删除钥匙串中的配对记录并关闭自动连接，当前连接仍可继续使用。
- 更换签名后，macOS 可能要求允许访问钥匙串。读取失败时请手动输入密钥。

## 登录 Mac 后自动启动

在「基础设置 → 与 Windows 配对」中开启「登录时自动启动」。下次登录这个 macOS 账户时，无界鼠标会在菜单栏启动。保持「记住安全密钥」和「启动后自动连接」开启，就能自动连接已配对的 Windows 电脑。网络尚未就绪时，客户端会在后台重试。

- 开关直接读取 macOS 登录项状态。若系统要求批准，点击「打开登录项设置」，允许无界鼠标登录时打开。
- 关闭「登录时自动启动」只会移除登录项，手动打开应用时仍可自动连接。
- 首次部署时也可在应用完全退出后运行 `open /Applications/无界鼠标.app --args --enable-launch-at-login`。普通启动不会主动添加登录项。

## 隐私与排查

- 仅在可信局域网内使用。设备名用于定位目标，同一密钥组的其他设备也可能连接。请检查组内所有设备。
- 未开启「记住安全密钥」时，退出后需重新输入密钥。请勿把真实密钥写入命令行、脚本或问题报告。
- 日志保存在 `~/Library/Logs/MWBMac/client.log`，上一次启动的日志为 `client.prev.log`。分享前请检查设备名、地址和文件路径等信息。
- 本地捕获计数只反映 Mac 端输入。仅用 Windows 控制 Mac 时，可用实际点击和打字结果判断接收是否正常。

## 回归测试

额外需要 Python 3。在仓库根目录运行以下命令。

```sh
./scripts/test.sh
```

测试使用模拟登录项检查启用、关闭、系统审批和外部设置变化，不修改系统登录项。其他测试覆盖配对保存条件、自动连接判断、设备名解析、默认端口、键鼠事件去重、不同设备的同号事件、包序号回绕、主通道和剪贴板通道握手、错误密钥拒绝、键鼠数据往返及中英文翻译表。协议测试使用回环地址和随机生成的测试密钥，不会向桌面注入键鼠事件。

可选运行 `MWB_TEST_KEYCHAIN=1 ./scripts/test.sh`，用独立的随机测试项验证钥匙串写入、跨进程读取、更新和删除。测试不读取应用的配对记录。

## 来源与许可

基于 [bunkmr/mac-mouse-without-borders](https://github.com/bunkmr/mac-mouse-without-borders/tree/3ce8586c5c5d81a458b934c636807aafcfa7922c) 的 Swift 客户端，保留上游图标和 [MIT 许可](LICENSE)。本仓库独立维护，主要改动包括 0.102 通信适配、设备名称连接、跨连接输入去重和本机构建脚本。

协议适配参考 [Microsoft PowerToys 的 Mouse Without Borders 模块](https://github.com/microsoft/PowerToys/tree/v0.102.3290/src/modules/MouseWithoutBorders)，相关许可见 [Microsoft MIT 许可](LICENSES/PowerToys.txt)。
