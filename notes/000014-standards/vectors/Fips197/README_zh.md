# FIPS 197 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ECB ACVP 向量，含 Monte Carlo 测试，来自 commit c719d09ba78c 的 ACVP-Server |
| `cavp/` | NIST 的 ECB 已知答案和多块 CAVP 向量，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `text.vec` | 标准中的示例和表格，含附录 A 和 B |
| `openssl.vec` | `tools/random/Fips197.py 197 30` 配合 OpenSSL 3.0.13：两种密钥编排，以及任意编排下的三种密码 |

这里没有外部来源给出 10、12 和 14 之外的轮数。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
