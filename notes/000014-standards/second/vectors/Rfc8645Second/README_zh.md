# RFC 8645 第二文本的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 文本的常量与示例，以及各范围的端点。两个使用 AES-256 的外部重密钥（external re-keying）示例不符合 5.2.1 与 5.3.1，文件中说明了从中取用了哪些内容。 |
| `../Sp80038d/`、`sample/` | Wycheproof 的向量，以及 NIST 针对 GCM 的 CAVP 向量中的每五个之一，即 nonce 为 96 位的那些 |

文本的示例仅有 128 位分组。此处没有任何外部来源提供其他分组大小或在字节内结束的字符串，随机向量则以 [Python](../../tools/random/Rfc8645Second.py) 逐步计算它们。

来源的许可条款：所引文档（依其自身条款）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
