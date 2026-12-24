# SP 800-38G 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 标准中的示例，以及其各要求的限制 |
| `nist.vec` | NIST 的九个 FF1 示例，经 Rust crate fpe 0.6.1 转发分发；以及 NIST 的十五个 FF3 示例，按 mysto/python-fpe 在 commit c51da06c72ca 的测试给出 |
| `acvp/` | NIST 关于 FF1 的 ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `wycheproof/` | Wycheproof 关于数字列表上 FF1 的向量，commit 3fa63dd0344a |
| `edges.vec` | 来自上面两组的用例：最长的消息、最短的消息和基数 2^16 |
| `bouncycastle.vec` | Bouncy Castle 1.87 在随机输入上的 FF1 和 FF3，即 `tools/random/Sp80038g.py 1 55` 输出的一部分 |

Bouncy Castle 拒绝可能值少于一百万的输入，且没有任何外部来源拥有 FF3 的这类输入。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；NIST 的示例（NIST）；fpe（MIT OR Apache-2.0）；python-fpe（Apache-2.0）。
