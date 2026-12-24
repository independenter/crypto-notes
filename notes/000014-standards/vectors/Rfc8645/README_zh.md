# RFC 8645 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 文本中的常量和示例。两个 AES-256 的示例与定义不一致，文件说明了它们如何被使用。 |
| `limits.vec` | 参数范围和最大尺寸，依文本写出 |
| `../Sp80038d/` | 已发布的 96 位 nonce 的 GCM 向量，单节的 GCM-ACPKM 就是 GCM |

示例只有 n = 128。对其他分组长度，随机向量来自文本在 [Python](../../tools/random/Rfc8645.py) 中的第二次呈现，而非来自某个外部实现。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
