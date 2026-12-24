# SP 800-38C 第二文本的向量

| 文件 | 来源 |
|---|---|
| `text.vec`、`example4.txt` | 标准中的示例，以及各范围的末端 |
| `cavp.vec` | NIST 关于 CCM 的 CAVP 向量中均匀间隔的行，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `acvp.vec` | NIST 的 ACVP-AES-CCM-1.0 中均匀间隔的行，位于 commit c719d09ba78c |
| `wycheproof.vec` | Wycheproof 关于 AES-CCM 的向量中均匀间隔的行，位于 commit 3fa63dd0344a |

完整文件从各第一文本的目录读取。此处没有任何外部来源提供输入不以整字节结束的 CCM。随机向量从外部的一个 AES 计算它。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
