# SP 800-108 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c |
| `cavp/` | NIST 关于计数器模式的 CAVP 向量，经 Python 包 cryptography_vectors 50.0.2 转发分发；以及另外两种模式的，经 Bouncy Castle（bc-csharp，commit b9c0074fb1b1）转发分发 |
| `botan/` | Botan 关于带标签、上下文和长度的三种模式的向量，commit a473354ff73b |
| `openssl/` | OpenSSL 关于 KMAC 的向量，commit 170c90a99158 |
| `limits.vec` | 长度限制、第 5 节和第 6 节的要求，以及附录 B 的一个实例，按文本写出 |

该标准没有示例。涉及 Triple DES 的用例被省去。NIST 的向量把固定输入数据作为单个字符串给出，其中含零字节的按印刷顺序读取。此处没有任何外部来源拥有重复的计数器、长度不是 8 的倍数的计数器，或 4.1 和 4.2 的防护，这些由随机向量从外部函数组合而成。

来源的许可条款：ACVP-Server（NIST）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；OpenSSL（Apache-2.0）；bc-csharp（MIT）。
