# Changelog / 更新记录

## [1.6.1](https://github.com/Niliyoah/mac-mouse-without-borders/releases/tag/v1.6.1) · 2026-12-28

First public release. An [Apple Silicon DMG](https://github.com/Niliyoah/mac-mouse-without-borders/releases/download/v1.6.1/MouseWithoutBorders-1.6.1-arm64.dmg) is available alongside the source. The app is ad hoc signed and not notarized by Apple. Hardware testing passed on Apple Silicon with PowerToys v0.103.3551. The Mac reconnected after the upgrade from 1.6.0 using its existing pairing.

首个公开正式版，提供源码和 [Apple Silicon 安装包](https://github.com/Niliyoah/mac-mouse-without-borders/releases/download/v1.6.1/MouseWithoutBorders-1.6.1-arm64.dmg)。应用采用临时签名，未经 Apple 公证。已在 Apple Silicon Mac 与 PowerToys v0.103.3551 上通过实机测试。从 1.6.0 升级后，客户端使用原有配对信息自动重连。

[Build and install / 构建与安装](docs/installation.md) · [Test coverage / 验证范围](docs/compatibility.md)

- Finder file transfers now require opt-in if no preference is saved. The switch takes effect immediately. Enabling or reconnecting skips existing clipboard files.<br>
  未保存选择时，复制文件自动发送默认关闭。开关即时生效，启用或重连时跳过已有文件。
- Finder filenames and thumbnails stay out of text and image sync. File headers use a virtual folder.<br>
  文件名和缩略图不再随普通剪贴板发送，文件头改用虚拟目录。
- Added a count-only support summary and removed key codes from routine keyboard diagnostics. CLI pairing now requires `--ask-key` or `--key-stdin` instead of a positional secret.<br>
  增加只含计数的脱敏摘要，移除常规键盘诊断中的键码。命令行密钥参数改为隐藏输入或标准输入。
- Added bilingual guides, screenshots, issue forms, CI and privacy checks.<br>
  补充中英文文档、界面截图、反馈模板、持续集成与隐私测试。

## 1.6.0

Automatic legacy and AuthenticatedStream v1 selection, manual overrides, verified protocol history and C# interoperability tests. See [hardware coverage](docs/compatibility.md).

新增新旧协议自动识别、手动切换、已验证协议记录和 C# 互通测试，详见[实机兼容性](docs/compatibility.md)。

## 1.5.x

| Version | Change / 变更 |
| --- | --- |
| 1.5.4 | Pinned local Apple Development identity and signature verification / 固定本机开发签名身份并验证签名 |
| 1.5.3 | Open at login through macOS login items / 支持登录时自动启动 |
| 1.5.2 | Keychain pairing, timed key reveal and automatic connection / 钥匙串配对、限时查看密钥与自动连接 |
| 1.5.1 | PowerToys 0.102 support, device lookup and input deduplication / 兼容 0.102，支持设备名连接和跨连接输入去重 |
