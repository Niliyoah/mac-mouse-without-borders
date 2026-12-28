# Build and install / 构建与安装

[English home](../README.md) · [中文首页](../README.zh-CN.md) · [Troubleshooting](troubleshooting.md)

## Prerequisites / 准备环境

Use macOS 13 or later with a Swift 6 toolchain from Xcode or Command Line Tools. You need Git and a local signing option. Python 3 and .NET are for tests only. Apple Silicon is the tested architecture.

需要 macOS 13 或更高版本、包含 Swift 6 工具链的 Xcode 或命令行工具，以及 Git。Python 3 和 .NET 仅用于测试。实测平台为 Apple Silicon。

```sh
git clone --branch v1.6.1 https://github.com/Niliyoah/mac-mouse-without-borders.git
cd mac-mouse-without-borders
swift --version
```

Alternatively, download `mac-mouse-without-borders-1.6.1-source.zip` and `SHA256SUMS` from the [v1.6.1 release](https://github.com/Niliyoah/mac-mouse-without-borders/releases/tag/v1.6.1). In the download directory, verify and extract the archive, then use method B. Method A stores a signing preference in Git and needs the clone above.

也可从 [v1.6.1 正式版](https://github.com/Niliyoah/mac-mouse-without-borders/releases/tag/v1.6.1) 下载 `mac-mouse-without-borders-1.6.1-source.zip` 和 `SHA256SUMS`。在下载目录校验并解压后，使用下方方式 B。方式 A 需要在 Git 中保存签名设置，请使用上面的克隆命令。

```sh
shasum -a 256 -c SHA256SUMS
unzip mac-mouse-without-borders-1.6.1-source.zip
cd mac-mouse-without-borders-1.6.1
```

## Choose one build method / 选择一种构建方式

**A. Regular use with a local Apple Development identity / 日常使用本机开发证书**

```sh
./scripts/configure-signing.sh
./scripts/build.sh
open dist
```

With multiple identities, run `security find-identity -v -p codesigning` and pass your chosen 40-character fingerprint to `./scripts/configure-signing.sh`. The script keeps the fingerprint in this clone’s local Git configuration. Private keys remain in Keychain. Reconfigure after cloning again or renewing the certificate. Subsequent builds need only `./scripts/build.sh`.

如果本机有多个身份，先用上面的 `security` 命令查看列表，再将选定的 40 位指纹作为参数传给 `./scripts/configure-signing.sh`。指纹只存入当前克隆的本地 Git 配置，私钥保留在钥匙串中。重新克隆或证书更新后需要重新配置。平时更新只需执行 `./scripts/build.sh`。

**B. Trial build without a certificate / 无开发者证书时临时试用**

Use a fresh checkout without a pinned signing identity. This is also the build path exercised in CI.

使用未固定签名身份的新克隆。CI 也使用这种方式检查应用包。

```sh
SIGN_IDENTITY=- ./scripts/build.sh
open dist
```

Temporary signing may lead to permission prompts after each rebuild. A checkout with a pinned identity rejects a different identity, including `-`. Neither method produces a notarized public installer.

临时签名可能导致每次重建后重新授权。已固定身份的克隆会拒绝其他签名，包括 `-`。以上两种方式均为本机构建，不提供经过公证的公开安装包。

## Install and pair / 安装与配对

1. Quit any existing instance. Drag `dist/无界鼠标.app` into Applications and open it. Click the mouse in the menu bar.<br>
   完全退出旧版本，将 `dist/无界鼠标.app` 拖到「应用程序」后打开，再点菜单栏鼠标图标。
2. Enable Mouse Without Borders on Windows. Enter the PC name and key on the Mac, then connect. Keep **Auto-detect** selected.<br>
   启用 Windows 的「无界鼠标」。在 Mac 填写电脑名称与密钥，保留「自动识别」并连接。
3. Allow Local Network and Accessibility when requested. For control from the Mac, check Input Monitoring too. Quit and reopen after changing permissions.<br>
   按提示允许本地网络、辅助功能。用 Mac 反向控制 Windows 时还需检查输入监控。权限改变后完全退出再打开。
4. Use a blank document to test a click, a short line of text and a paste. For a file test, use a disposable file and check the destination.<br>
   用空白文档验证点击、输入和粘贴。传输测试请用无隐私的临时文件，并核对接收位置。

## Startup and updates / 自动启动与更新

To connect after login, enable all three pairing options. If macOS requests approval for the login item, approve it in System Settings. If the PC is offline, the Mac retries in the background. Startup takes place after account login.

在配对区开启「记住安全密钥」「启动后自动连接」和「登录时自动启动」。如系统提示批准登录项，请在系统设置中处理。登录这个 macOS 账户后应用才会启动，电脑离线时客户端会在后台重试。

To remove pairing data, turn off **Remember security key** before uninstalling. Turn off **Open at login**, quit the app and remove its bundle. Local logs and preferences are separate from the app bundle. See [Privacy](../PRIVACY.md).

卸载前关闭「记住安全密钥」以删除配对项，关闭「登录时自动启动」，退出应用并移除应用包。日志和偏好设置与应用包分开保存，详见[隐私说明](../PRIVACY.md)。
