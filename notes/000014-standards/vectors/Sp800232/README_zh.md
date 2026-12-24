# SP 800-232 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `wycheproof/` | Wycheproof 关于 Ascon-AEAD128 的向量，commit 3fa63dd0344a |
| `ascon-c/` | 设计者的四个函数的已知答案，来自 ascon/ascon-c 在 commit 446347f21b20 |
| `openssl/` | OpenSSL 关于 Ascon-AEAD128 的向量，commit 170c90a99158，含 67 个伪造。两个 nonce 长度不同的用例被省去 |
| `text.vec` | 标准中的表格、示例和限制 |
| `zig.vec` | 1 至 12 轮的置换与各哈希函数，由 `outside/ascon.zig` 用 Zig 0.17.1 计算 |
| `bouncycastle.vec` | 四个函数，由 `outside/Ascon.java` 用 Bouncy Castle 1.87 计算 |

此处没有任何外部来源给出 13 至 16 轮的置换，因此表 5 的前四个常量仅依托文本。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；OpenSSL（Apache-2.0）；ascon-c（CC0-1.0）。
