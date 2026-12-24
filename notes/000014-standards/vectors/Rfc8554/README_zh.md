# RFC 8554 的向量

| 文件 | 来源 |
|---|---|
| `text.vec`, `text-long.vec`, `text-tall.vec` | 附录 F：验证，以及测试用例 2 的私钥所给出的内容。第 4 和 5.2 节的限制 |
| `java-short.vec`, `java-long.vec` | 经由 `java/Vectors.java` 的 Bouncy Castle 1.87，带有对改动的 HSS 签名的判定，OpenJDK 21 也有同样判定 |
| `java-mixed.vec` | 同上，但用于 RFC 9858 的参数集，它们给出 m ≠ n 的对和更短的三层密钥，每行前加 `mixed.` |
| `botan/` | randombit/botan 在 commit a473354ff73b 的测试数据，用 cisco/hash-sigs 制作：公钥、两层和八层的 HSS 签名，以及拒绝情形 |
| `liboqs/` | open-quantum-safe/liboqs 在 commit b1cbbb105ca2 的已知答案，覆盖高度 5 到 20 |
| `mbedtls/` | Mbed-TLS/TF-PSA-Crypto 在 commit 9cf5b1cd131d 的测试数据中的判定，针对 pyhsslms、hsslms 和 hash-sigs 的签名 |
| `limits.vec` | 示例、常量和失败情形，依文本写出 |

整棵树的构建至高度 10，高度 15 的树只构建单个节点。对 LM-OTS 密钥或签名追加一个字节后的判定取自文本。

`java-long.vec` 中，程序输出的随机一部分被保留。

来源的许可条款：所引文档（各自的条款）；Botan（BSD-2-Clause）；liboqs（MIT）；TF-PSA-Crypto（Apache-2.0 OR GPL-2.0-or-later）。
