# Security policy / 安全问题

## Reporting privately / 私下报告

Use the repository’s **Security → Report a vulnerability** option when available. If you cannot see it, open an issue titled **Request for private security contact** with no technical details. Wait for a private contact method before sending a report. See [GitHub’s reporting guidance](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability).

如仓库提供 **Security → Report a vulnerability**，请从该入口私下提交。若入口不可用，请只创建标题为 **请求安全问题私下联系方式** 的议题，不附技术细节。等维护者提供私下联系方式后再提交报告。

In private, include the affected versions, direction of control, observed impact and a minimal example with synthetic data. Never share a pairing key, signing certificate, private key, identifying screenshot or raw log. Keep sensitive details out of issue titles, comments, pull requests and public forks.

私下报告时请提供受影响版本、控制方向、影响范围及使用模拟数据的最小复现。请勿提供配对密钥、签名证书、私钥、含身份信息的截图或原始日志。议题、评论、拉取请求与公开分支中均不要披露细节。

## Scope / 范围

Please identify whether you tested 1.6.0 or the development branch. Review covers pairing, input, local data, clipboard and file transfer in this client. For a problem specific to Microsoft PowerToys, follow [Microsoft’s security policy](https://github.com/microsoft/PowerToys/security/policy).

请标明客户端 1.6.0 或开发分支。关注范围包括配对、输入、本机数据、剪贴板和文件传输。仅涉及 PowerToys 的问题请遵循微软安全政策。

## If a key was shared / 密钥意外泄露

Disconnect the affected devices. Regenerate the key in PowerToys, forget the previous pairing on the Mac and pair only the computers you recognize. Review [data sharing and local storage](PRIVACY.md).

断开相关设备，在 PowerToys 重新生成密钥。删除 Mac 端原配对，只重新连接你认识的设备。请参阅[数据与隐私](PRIVACY.md)。
