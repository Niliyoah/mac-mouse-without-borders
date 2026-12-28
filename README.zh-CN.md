# 无界鼠标 · macOS

[English](README.md) · **简体中文** &nbsp; | &nbsp; [安装指南](docs/installation.md) · [兼容性](docs/compatibility.md) · [常见问题](docs/troubleshooting.md) · [更新记录](CHANGELOG.md)

用 Windows 的一套键盘和鼠标控制 Mac。把光标推过屏幕边缘就能切换电脑，在 Windows 复制的文字可以直接粘贴到 Mac。要把 Mac 文件发回 Windows，拖到 Mac 屏幕边缘松手即可。

这是一个用 Swift 开发的非官方菜单栏客户端，适配 [Microsoft PowerToys 的无界鼠标模块](https://github.com/microsoft/PowerToys/tree/main/src/modules/MouseWithoutBorders)，基于 [bunkmr 的 macOS 客户端](https://github.com/bunkmr/mac-mouse-without-borders) 独立维护。

**[v1.6.1 正式版](https://github.com/Niliyoah/mac-mouse-without-borders/releases/tag/v1.6.1)** · **macOS 13 及以上** · **[MIT 许可](LICENSE)**

**[下载 Apple Silicon 安装包（DMG）](https://github.com/Niliyoah/mac-mouse-without-borders/releases/download/v1.6.1/MouseWithoutBorders-1.6.1-arm64.dmg)** · [SHA-256 校验文件](https://github.com/Niliyoah/mac-mouse-without-borders/releases/download/v1.6.1/MouseWithoutBorders-1.6.1-arm64.dmg.sha256) · [安装或自行编译](docs/installation.md)

应用使用临时签名，**未经 Apple 公证**，首次启动可能被 macOS 拦截。打开前请阅读[安装指南](docs/installation.md)。此安装包不支持 Intel Mac。

<p align="center">
  <img src="docs/images/basics-zh.png" width="46%" alt="配对面板，显示已隐藏的密钥、新版协议和两台设备布局">
  <img src="docs/images/transfer-zh.png" width="46%" alt="文件传输面板，已开启边缘投放，复制文件自动同步处于关闭状态">
</p>

*截图展示 1.6.1 界面，设备信息为示例。应用安装后显示为「无界鼠标」。*

## 第一次连接

1. 在 Windows 的 PowerToys 中启用「无界鼠标」，查看设备名称和安全密钥。
2. 在 Apple Silicon Mac 上打开 DMG，把「无界鼠标」拖入「应用程序」，推出磁盘后从「应用程序」打开。
3. 点菜单栏鼠标图标，在「基础设置」填写 Windows 设备名称和安全密钥，点击「连接」。按提示允许本地网络和辅助功能权限。
4. 在 PowerToys 中按实际位置排列屏幕。把 Windows 光标推向 Mac，在空白文档中试试点击和打字。

**请在可信网络中使用。** 持有同一密钥的其他设备也可能连接。连接后文本会自动同步，配对前请先了解[数据与隐私](PRIVACY.md)。

## 日常使用

| 场景 | 操作 |
| --- | --- |
| 登录后自动连接 | 开启「记住安全密钥」「启动后自动连接」「登录时自动启动」。验证通过的配对信息保存在钥匙串中。 |
| 升级 PowerToys | 在「基础设置 → 高级网络设置 → 通信协议」保留「自动识别」。连接后，配对面板会显示实际协议。 |
| 向 Windows 发送文件 | 从 Finder 拖到 Mac 屏幕边缘，看到投放区高亮后松手。文件会传到 Windows 桌面的 **MouseWithoutBorders** 文件夹。 |
| 管理剪贴板 | 在「文件传输」中设置图片同步。1.6.1 默认关闭 Finder 复制文件自动同步，已保存的开关设置会保留。开启后，复制文件就会触发发送，无需粘贴。 |
| 调整操作习惯 | 在「基础设置」调整屏幕布局和指针速度，在「键盘映射」中配置快捷键与鼠标按键。 |

## 实机兼容性

**1.6.1 已在 Apple Silicon Mac 与 PowerToys v0.103.3551 上通过实机测试。** 从 1.6.0 升级后，Mac 沿用已保存的配对信息自动重连，并识别出新版协议。

| Mac 客户端 | Windows 端 PowerToys | 实际协议 | 实机结果 |
| --- | --- | --- | --- |
| 1.6.1 | v0.103.3551 | AuthenticatedStream v1 | 替换升级、自动重连及双向认证通过 |
| 1.6.0 | v0.102.3290.0 | 旧版协议 | 自动重连及双向认证通过 |
| 1.6.0 | v0.103.3551 | AuthenticatedStream v1 | 升级后自动切换协议，Windows 键鼠控制 Mac、Windows 向 Mac 粘贴文本及 Mac 向 Windows 拖放文件均已验证 |

更多测试方向、其他构建及 Intel Mac 的验证范围见[兼容性说明](docs/compatibility.md)。识别机制见[协议说明](docs/protocol.md)。

## 开发与测试

在安装了 Swift 6 工具链和 Python 3 的 Mac 上运行 `./scripts/test.sh`。需要同时测试新版协议时，安装 .NET 10 SDK 后运行以下命令。

```sh
MWB_TEST_DOTNET=1 ./scripts/test.sh
```

[参与贡献](CONTRIBUTING.md) · [反馈问题](https://github.com/Niliyoah/mac-mouse-without-borders/issues/new/choose) · [报告安全问题](SECURITY.md)

## 来源与许可

基于 [bunkmr/mac-mouse-without-borders 的 3ce8586 版本](https://github.com/bunkmr/mac-mouse-without-borders/tree/3ce8586c5c5d81a458b934c636807aafcfa7922c)，保留上游图标和 [MIT 许可](LICENSE)。本仓库独立维护协议识别、设备名解析、键鼠去重、钥匙串配对和构建脚本。

测试端包含微软的 [AuthenticatedStream.cs](https://github.com/microsoft/PowerToys/blob/v0.103.3551/src/modules/MouseWithoutBorders/App/Core/AuthenticatedStream.cs)，详见 [Microsoft MIT 许可](LICENSES/PowerToys.txt)。
