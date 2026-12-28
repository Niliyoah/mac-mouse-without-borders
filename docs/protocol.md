# Protocol selection / 协议识别

[Compatibility](compatibility.md) · [Troubleshooting](troubleshooting.md) · [Source](../Sources/MWBMacClientCore/WireStream.swift)

## Negotiation / 协商

The Mac connects to the chosen computer using its name or address. The first four bytes of the normal handshake determine the candidate protocol for that connection. Detection does not query a PowerToys version API or enumerate the network.

Mac 按设备名称或地址连接指定电脑，根据正常握手的前四个字节判断候选协议。识别过程无需查询 Windows 版本接口或扫描网段。

| Input / 输入 | Behavior / 处理 |
| --- | --- |
| `MWB` followed by version 1 | AuthenticatedStream v1. Check connection role, channel and peer identity. / 校验连接角色、通道和设备身份。 |
| `MWB` with an unknown version | Stop and report an unsupported version. / 停止并提示不支持该版本。 |
| Other header | Attempt the legacy handshake only if the configured mode and saved history allow it. / 仅当设置和历史记录允许时尝试旧版握手。 |

A failed authentication never triggers a retry with a weaker protocol. [ProtocolRegistry](../Sources/MWBMacClientCore/ProtocolRegistry.swift) saves verified choices by host, address and peer name. A PC upgrade can move automatically to authenticated v1. Automatic mode rejects a return to legacy for a known authenticated peer. After an intentional rollback, verify the PC first, disconnect and select Legacy manually. Restore Auto-detect before upgrading again.

认证失败不会触发降级重试。客户端按主机、地址与对端名称记录已验证的协议。升级时支持自动改用新版，自动模式会阻止已识别为新版的设备退回旧版。确实回退 Windows 版本时，请先核对设备，再断开并手动选择旧版。下次升级前切回自动识别。

## Connections / 连接

- **TCP 15101** carries input, control messages and small clipboard payloads by default. Multiple connections can deliver the same events. [RemoteInputGate](../Sources/MWBMacClientCore/RemoteInputGate.swift) compares source and packet IDs before delivery.<br>
  默认主通道承载键鼠、控制消息和小型剪贴板数据。按来源和包编号去重，保留正常双击与重复输入。
- **TCP 15100** carries file and large clipboard transfers by default. With a custom main port, the default transfer port is one lower. The Windows peer can initiate a return connection.<br>
  文件与大剪贴板载荷默认走主端口减一的独立连接，Windows 可主动回连。防火墙需允许可信设备间的相应通信。

## Upstream references / 上游参考

[PowerToys v0.102.3290](https://github.com/microsoft/PowerToys/tree/v0.102.3290/src/modules/MouseWithoutBorders) · [AuthenticatedStream v1](https://github.com/microsoft/PowerToys/blob/v0.103.3551/src/modules/MouseWithoutBorders/App/Core/AuthenticatedStream.cs) · [Test peer](../Tests/Peer103/Program.cs) · [Microsoft license](../LICENSES/PowerToys.txt)
