# Mouse Without Borders for macOS

**English** · [简体中文](README.zh-CN.md) &nbsp; | &nbsp; [Install](docs/installation.md) · [Compatibility](docs/compatibility.md) · [Troubleshooting](docs/troubleshooting.md) · [Changes](CHANGELOG.md)

Control a Mac with the keyboard and mouse attached to your Windows PC. Move the pointer across the screen edge, paste text across computers, or drop a file at the edge of the Mac display to send it to Windows.

This independent Swift menu bar app works with [Mouse Without Borders in Microsoft PowerToys](https://github.com/microsoft/PowerToys/tree/main/src/modules/MouseWithoutBorders). It builds on [bunkmr’s macOS client](https://github.com/bunkmr/mac-mouse-without-borders). Microsoft does not maintain this project.

**[v1.6.1 · Stable release](https://github.com/Niliyoah/mac-mouse-without-borders/releases/tag/v1.6.1)** · **macOS 13+** · **[MIT](LICENSE)**

**[Download for Apple Silicon (.dmg)](https://github.com/Niliyoah/mac-mouse-without-borders/releases/download/v1.6.1/MouseWithoutBorders-1.6.1-arm64.dmg)** · [SHA-256](https://github.com/Niliyoah/mac-mouse-without-borders/releases/download/v1.6.1/MouseWithoutBorders-1.6.1-arm64.dmg.sha256) · [Install or build from source](docs/installation.md)

The app is ad hoc signed and **not notarized by Apple**. macOS may block the first launch. Read the [installation guide](docs/installation.md) before opening. This package does not run on Intel Macs.

<p align="center">
  <img src="docs/images/basics-en.png" width="46%" alt="Pairing panel with a masked key, Authenticated v1 and two screens">
  <img src="docs/images/transfer-en.png" width="46%" alt="Files panel with edge drop enabled and automatic Finder transfers off">
</p>

*Version 1.6.1 with sample devices. The app appears as 无界鼠标 in Applications.*

## Get connected

1. On Windows, enable **Mouse Without Borders** in PowerToys. Keep the device name and security key handy.
2. On an Apple Silicon Mac, open the DMG, drag **无界鼠标** to Applications, eject the disk image and open the app from Applications.
3. Open the menu bar icon, enter the Windows device name and key under **Basics**, and click **Connect**. Allow local network access and Accessibility when prompted.
4. Arrange the screens in PowerToys. Move the Windows pointer toward the Mac and try typing in an empty text document.

**Use a trusted network.** Computers that share the key can connect. Text syncs automatically while connected. Read [what the app shares](PRIVACY.md) before pairing.

## Everyday use

| Task | How it works |
| --- | --- |
| Reconnect after login | Choose **Remember security key**, **Connect automatically at launch**, and **Open at login**. The verified pairing is saved in Keychain. |
| Upgrade PowerToys | Leave **Basics → Advanced network settings → Protocol** on **Auto-detect**. The pairing panel shows the negotiated protocol. |
| Send a file to Windows | Drag from Finder to the highlighted Mac screen edge and release. Look in the **MouseWithoutBorders** folder on the Windows desktop. |
| Control clipboard sharing | Set image sync under **Files**. In 1.6.1, Finder file transfer defaults to off unless you previously saved a preference. Enabling it sends files without a paste step. |
| Customize input | Adjust screen layout and pointer speed in **Basics**. Configure shortcuts and mouse buttons in **Keys**. |

## Tested configurations

**1.6.1 passed hardware testing on Apple Silicon with PowerToys v0.103.3551.** After replacing 1.6.0, the Mac reconnected using the saved pairing and selected AuthenticatedStream v1 automatically.

| Mac client | Windows PowerToys | Connection | Observed on hardware |
| --- | --- | --- | --- |
| 1.6.1 | v0.103.3551 | AuthenticatedStream v1 | Upgrade, automatic reconnection and mutual authentication |
| 1.6.0 | v0.102.3290.0 | Legacy | Automatic reconnection and mutual authentication |
| 1.6.0 | v0.103.3551 | AuthenticatedStream v1 | Automatic switch after upgrade, Windows keyboard and mouse on Mac, Windows-to-Mac text paste, Mac-to-Windows file drop |

See [test coverage and limits](docs/compatibility.md) for directional checks, other builds and Intel Macs. The [protocol notes](docs/protocol.md) explain how detection works.

## Development

Run `./scripts/test.sh` with Python 3 and a Swift 6 toolchain on macOS. Install .NET 10 only for the extended interoperability suite.

```sh
MWB_TEST_DOTNET=1 ./scripts/test.sh
```

[Contributing](CONTRIBUTING.md) · [Report a problem](https://github.com/Niliyoah/mac-mouse-without-borders/issues/new/choose) · [Security reports](SECURITY.md)

## Credits and license

Based on [bunkmr/mac-mouse-without-borders at 3ce8586](https://github.com/bunkmr/mac-mouse-without-borders/tree/3ce8586c5c5d81a458b934c636807aafcfa7922c), including the app icon and [MIT license](LICENSE). This repository maintains protocol detection, device lookup, input deduplication, Keychain pairing and build scripts independently.

The test peer includes Microsoft’s [AuthenticatedStream.cs](https://github.com/microsoft/PowerToys/blob/v0.103.3551/src/modules/MouseWithoutBorders/App/Core/AuthenticatedStream.cs) under the [Microsoft MIT license](LICENSES/PowerToys.txt).
