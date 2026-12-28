# Contributing / 参与贡献

English and Chinese contributions are welcome. For security issues use [the private reporting process](SECURITY.md). For other problems, include the exact Windows PowerToys build, Mac client version, macOS version, processor, connection direction and the actual protocol shown on the pairing panel.

欢迎中英文贡献。安全问题请走[私下报告流程](SECURITY.md)。一般问题请提供 PowerToys 完整构建号、Mac 客户端版本、macOS 版本、处理器、控制方向和配对面板显示的实际协议。

## Where to work / 代码结构

| Path | Responsibility / 用途 |
| --- | --- |
| [MWBMacClientApp](Sources/MWBMacClientApp) | Menu bar, settings, pairing and startup / 菜单栏、设置、配对与启动 |
| [MWBMacClientCore](Sources/MWBMacClientCore) | Connections, protocols, input, clipboard and files / 连接、协议、键鼠、剪贴板与文件 |
| [mwbmac](Sources/mwbmac) | Command-line diagnostics and offline checks / 命令行诊断与离线自检 |
| [Tests](Tests) | Swift tests, Python legacy peer and C# interoperability peer / Swift 测试及两套模拟对端 |
| [scripts](scripts) | Build, signing, tests and documentation checks / 构建、签名、测试与文档检查 |

## Before opening a pull request / 提交前

Start with the [build guide](docs/installation.md). Keep each change focused, retain existing license headers and update both READMEs for user-visible changes. Add English interface entries to [Localization.swift](Sources/MWBMacClientCore/Localization.swift). Use synthetic hostnames and throwaway data in screenshots and tests.

请先阅读[构建指南](docs/installation.md)。每次提交聚焦一项改动，保留已有许可声明。影响使用的改动请更新双语首页，界面文案同步补充英文。截图与测试使用虚构设备名和临时数据。

```sh
python3 scripts/check-docs.py
./scripts/test.sh
git diff --check
```

- **Protocol changes** require the extended suite on macOS with Python 3 and .NET 10. Run `MWB_TEST_DOTNET=1 ./scripts/test.sh`. The macOS workflow also checks an ad hoc build without private certificates.
- **Keychain changes** can be tested locally with `MWB_TEST_KEYCHAIN=1 ./scripts/test.sh`. This creates and removes an isolated test item. CI does not need Keychain access.
- **CLI pairing** uses `mwbmac <host> <port> --ask-key` for a hidden terminal prompt. For automation pass `--key-stdin` with a private pipe. Never put a real key in command arguments, shell history, screenshots or test fixtures.

协议修改请运行 .NET 扩展套件。钥匙串测试仅在本地按需启用，测试会创建并删除独立项目。命令行手动连接请用 `--ask-key` 隐藏输入，自动化用 `--key-stdin` 从私有管道读取。不要把真实密钥写进参数、历史记录、截图或测试数据。

## Hardware checklist / 实机清单

Use a trusted pair and disposable content. Record each direction separately. Confirm reconnection after restart, one click and a deliberate double-click, typed text, a short paste, an image and a small file. Check the received file on disk. For file opt-in, verify that an earlier copy stays local and a fresh copy triggers transfer. Describe checks you could not run.

请使用可信设备和临时数据，分方向记录重连、单击、正常双击、打字、文本与图片粘贴、小文件落盘。开启文件同步前复制的文件应保留在本地，开启后新复制的文件才应发送。请注明未测试的项目。
