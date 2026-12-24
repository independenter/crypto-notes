# RFC 9383 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 第 3.2 节、附录 C，以及 3.2 到 3.4 中条件的两侧 |
| `botan/` | [Botan](https://github.com/randombit/botan) 在 commit a473354ff73b 的 `spake2p_custom.vec` 和 `ec_groups.txt`：用其他点 M 和 N 在 P-256、P-384、P-521、三条 Brainpool 曲线和 numsp512d1 上的运行 |
| `matter.json` | [connectedhomeip](https://github.com/project-chip/connectedhomeip) 在 commit 3e201930b301 和 [matter.js](https://github.com/project-chip/matter.js) 在 commit aec864d19595 的测试和页面中的值：draft 01 直到转录哈希的向量、P-256 上和不在其上的点，以及注册记录。Matter 只把通行码给 PBKDF，所以这些记录从其输出开始。 |

这里没有任何外部来源有 Edwards 曲线的向量、PBKDF 输入的向量或错误确认的向量。对这些，随机向量从外部实现取得群、KDF 和 MAC，但不取协议的步骤。

来源的许可条款：所引文档（各自的条款）；Botan（BSD-2-Clause）；connectedhomeip（Apache-2.0）；matter.js（Apache-2.0）。
