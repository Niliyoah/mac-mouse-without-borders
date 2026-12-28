# Troubleshooting / 常见问题

[English home](../README.md) · [中文首页](../README.zh-CN.md) · [Installation](installation.md)

| Symptom / 现象 | Next check / 排查方法 |
| --- | --- |
| Device not found / 设备未找到 | Check the Windows device name. Enter the LAN address in the same field to rule out name resolution. / 核对 Windows 设备名，也可以在同一栏填局域网 IP 排除名称解析问题。 |
| Handshake rejected / 握手被拒绝 | Verify the key on Windows, then check the protocol selection. A known authenticated peer cannot downgrade automatically. / 核对 Windows 密钥与协议设置，已识别为新版的设备不能自动降级。 |
| Connected but cannot type / 已连接但无法输入 | For Windows → Mac, check Accessibility, then click and type in a blank Mac document. Input Monitoring and local capture counters describe the other direction. / Windows 控制 Mac 时先查辅助功能，用空白文档点击打字。输入监控与本机捕获计数反映反向控制。 |
| Wrong screen edge / 跨屏方向不对 | Align the two layouts. After moving the edge, reconnect to reposition the file drop zone. / 核对两端布局，更改边缘后重连以刷新文件投放区域。 |
| File missing / 文件未找到 | Release over the highlighted edge. Check file transfers in PowerToys and look in **Desktop → MouseWithoutBorders**. Allow the return connection on the transfer port. / 在高亮区松手，核对 PowerToys 文件传输设置、桌面接收目录及回连端口。 |
| Copied file stays local / 复制文件没有发送 | In 1.6.1, turn on automatic file sync under **Files**, then copy a new file. Older clipboard items are skipped. / 1.6.1 需先在「文件传输」主动开启同步，再复制文件。开启前已复制的文件不会补发。 |
| Large image delayed / 大图延迟 | Enable image sync, switch back to Windows and wait briefly. Check the separate transfer channel. / 开启图片同步，切回 Windows 稍等片刻，检查独立传输通道。 |
| Asked for permission again / 再次要求授权 | Keep the bundle identifier, install path and signing identity stable. After changes fully quit and reopen. / 保持应用标识、路径和签名身份一致，变更后完全退出再打开。 |

## Sharing diagnostics / 分享诊断

In the development build, open **Logs & Help → Open log window** or press ⌘L. Choose **Copy safe summary** and review the event counts. Counts describe the recent log window. Two incoming clipboard batches can represent one copy, and a deduplication notice can represent many packets.

开发版可按 ⌘L 打开日志窗口，点击「复制脱敏摘要」。摘要统计最近的日志条目。同一次复制可能留下两条接收记录，去重提示次数也不等于被拦截的包数。

Raw logs can contain identifiers. If using an older build, describe symptoms and versions manually. See [Privacy](../PRIVACY.md) before filing an issue.

原始日志可能含有标识信息。旧版本请手动描述现象、方向和版本，提交前阅读[隐私说明](../PRIVACY.md)。
