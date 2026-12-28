# Data and privacy / 数据与隐私

[English home](README.md) · [中文首页](README.zh-CN.md) · [Security](SECURITY.md)

This client lets another computer deliver keyboard and mouse input to your Mac. Pair only on a network you trust. Any computer with your group key may be able to connect, even if you typed a different computer’s name. Review all devices in PowerToys.

本客户端允许另一台电脑在 Mac 上操作键盘和鼠标。请只在可信网络中配对。设备名称用于定位电脑，同一密钥组的其他设备也可能连接。请核对 PowerToys 中的所有设备。

## What moves between devices / 设备间传输的数据

| Data / 数据 | Behavior / 行为 |
| --- | --- |
| Input / 键鼠 | Input events travel between computers during control. Accessibility allows the Mac to apply remote events. Input Monitoring concerns local capture. / 跨屏时传递键鼠事件。辅助功能用于执行远端输入，输入监控用于捕获本机输入。 |
| Text / 文本 | Clipboard text can transfer automatically, including rich formats. Copying a password can share it with another computer. Quit the app before copying sensitive data. / 剪贴板文本可自动同步，包括富文本。复制密码也可能发往其他电脑，处理敏感内容前请退出应用。 |
| Images / 图片 | Check image sync under **Files**. Large items can use a separate return connection. / 在「文件传输」查看图片同步设置，大型载荷可能通过独立回连传输。 |
| Files / 文件 | Edge drop sends selected files. Multiple items or folders can be packed into a temporary ZIP. On 1.6.1, automatic transfer of copied files defaults to off when no choice is saved. An explicit preference is retained. / 屏幕边缘投放会发送所选文件。多个文件或文件夹可能打包为临时 ZIP。1.6.1 未保存过选择时默认关闭复制文件自动发送，已保存的开关值继续生效。 |

**Check the file switch after upgrading.** In 1.6.0, automatic file transfer was on by default. When enabled, copying a local file can send it without a paste action, including copies made outside Finder. Turning it off stops future detections. It cannot recall a transfer already started. In 1.6.1 the transfer header uses a virtual folder and the file name. Older versions included the source path.

**升级后请检查文件开关。** 1.6.0 复制文件自动发送默认开启。启用时，其他应用复制到剪贴板的本地文件也可能触发发送，无需粘贴。关闭后不再检测新的复制动作，不能撤回已发起的传输。1.6.1 文件头使用虚拟目录和文件名，旧版会包含来源路径。

## Stored on the Mac / 本机保存内容

- **Keychain.** Remembering the key saves the latest verified pairing. Changing the destination prevents automatic reuse. Turning off the option removes the pairing and disables automatic connection. The eye button reveals the key for up to 15 seconds.<br>
  **钥匙串**保存最近一次已验证的配对。更改目标后不自动复用。关闭记住密钥会删除配对并停用自动连接。眼睛按钮最多显示密钥 15 秒。
- **Preferences.** Device names, network settings, layout, key mappings and verified protocol history can persist locally. Forgetting a key leaves these settings intact. Login items are managed by macOS.<br>
  **偏好设置**可能保留设备名称、网络设置、布局、映射和已验证的协议历史。忘记密钥不会删除这些设置。登录项由 macOS 管理。
- **Diagnostics.** Current and previous startup logs live in `~/Library/Logs/MWBMac/client.log` and `client.prev.log`. Raw logs can contain device names, addresses, file paths, event timing and diagnostic details. Clearing the visible log does not erase the files.<br>
  **诊断日志**可能包含设备名称、地址、文件路径、事件时间与调试细节。清空日志窗口不会删除磁盘上的文件。

Use **Copy safe summary** in the development build to copy only fixed labels and counts from up to 200 recent log lines. Like other copied text, the summary can sync to connected computers. Review it before sharing. Never attach raw logs, pairing screenshots with a visible key, or private files to a report.

开发版「复制脱敏摘要」只提取最近最多 200 条日志的固定分类与计数。和其他文字一样，摘要可能同步给已连接电脑。分享前请复核。请勿附上原始日志、露出密钥的配对截图或私人文件。
