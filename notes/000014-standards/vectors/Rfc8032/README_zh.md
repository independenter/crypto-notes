# RFC 8032 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 第 7 节，以及第 2 节和 8.6 节中给出值的陈述，还有 3、5.1、8.3 和 8.5 节建议的种种情形 |
| `code.vec` | `code.py RFC ERRATA 8032 12`：第 6 节和附录 A 的代码的结果，也在 erratum 7031 的十二个签名上运行 |
| `sign.input` | 7.1 节和附录 B 所引的文件，按 Python 包 cryptography_vectors 50.0.2 的再分发版 |
| `wycheproof/` | Wycheproof，commit 3fa63dd0344a |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c |
| `cctv/` | C2SP 的 CCTV 在 commit b88c4b206254 的 `ed25519/ed25519vectors.json`：低阶点以及非规范的编码 |

对 CCTV 签名的判定由它们的标志得出。普通方程的标志是在 k 被约减后设置的，所以它用于第 6 节，而对 5.1.7 只在约减不改变任何东西时使用。

这里没有任何外部来源给出第 3 节在不同于第 5 节的参数下的内容，或 k 未约减的普通方程。期望值来自 `tools/random/Rfc8032.py` 和附录 A 的类。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；CCTV ed25519（BSD-3-Clause）。
