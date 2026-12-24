# SP 800-38D 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 关于 GCM、GMAC 和 XPN 的 ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `cavp/` | NIST 关于 GCM 的 CAVP 向量，经 Python 包 cryptography_vectors 50.0.2 转发分发 |
| `wycheproof/` | Wycheproof 关于 AES-GCM 和 AES-GMAC 的向量，commit 3fa63dd0344a |
| `text.vec` | 标准中的示例、限制和表格，以及 IV 的各字段 |
| `wrap.vec` | 计数器回绕的 Wycheproof 向量，为短运行而重复 |
| `rfc8452.vec` | RFC 8452 附录 A 中 GHASH 的示例 |

此处没有任何外部来源给出在字节内部结束的字符串上的 GCTR。随机向量切分一段由外部 AES 加密的计数器块流。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
