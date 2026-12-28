# Compatibility / 兼容性

[English home](../README.md) · [中文首页](../README.zh-CN.md) · [Protocol](protocol.md)

## Hardware checks / 实机验证

### Mac client 1.6.1

Hardware testing passed on an Apple Silicon Mac paired with PowerToys v0.103.3551. After the app upgrade, the saved pairing was reused, the PC authenticated with AuthenticatedStream v1 and the login item remained enabled. Legacy support in 1.6.1 was checked with the loopback test peer.

1.6.1 已在 Apple Silicon Mac 和 PowerToys v0.103.3551 上通过实机测试。升级后沿用原配对自动连接，以 AuthenticatedStream v1 完成双向认证，登录启动设置保留。1.6.1 对旧协议的验证来自本机回环测试。

### Mac client 1.6.0

The following checks were recorded on the same Mac before and after upgrading PowerToys.

以下是同一台 Mac 在 Windows 端升级 PowerToys 前后的实测记录。

| PowerToys | Protocol / 协议 | Tested workflow / 已验证场景 |
| --- | --- | --- |
| v0.102.3290.0 | Legacy | Mac launch, automatic reconnection, protocol detection and mutual authentication / 启动后自动重连、协议识别、双向认证 |
| v0.103.3551 | AuthenticatedStream v1 | Upgrade without re-pairing, automatic selection and reconnection / Windows 升级后自动切换协议并重连 |
| v0.103.3551 | Windows → Mac | Mouse click, typing and text paste / 鼠标点击、键盘输入和文本粘贴 |
| v0.103.3551 | Mac → Windows | Single file dropped at the Mac edge, requested by Windows and sent by the Mac / 在 Mac 屏幕边缘投放单个文件，Windows 主动拉取，Mac 完成发送 |

A sender completion message records bytes sent. Check the actual file under **Desktop → MouseWithoutBorders** on Windows to verify saving. The transfer does not target an arbitrary Explorer window.

发送端完成日志表示数据已发出。确认落盘需在 Windows 桌面的 **MouseWithoutBorders** 目录检查文件，不能直接指定任意资源管理器窗口。

## What remains to check / 待验证范围

- Intel Macs, other Windows builds, reverse keyboard control, image paste, large transfers and multiple simultaneous peers need separate coverage.<br>
  Intel Mac、其他 Windows 构建、反向键盘控制、图片粘贴、大文件和多设备并发需分别验证。

## Repeatable checks / 可重复测试

`./scripts/test.sh` exercises the legacy protocol with a Python loopback peer. `MWB_TEST_DOTNET=1 ./scripts/test.sh` also runs 18 cases against the Microsoft C# stream implementation with simulated application packets. No physical Windows session is required. See [contributing](../CONTRIBUTING.md).

常规测试用 Python 回环端验证旧协议。扩展测试使用微软 C# 通信类及模拟应用消息运行 18 项用例。两类测试都能在 Mac 上执行，实机控制效果需另行确认。
