# SP 800-38F 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 关于 KW 和 KWP 的 ACVP 向量的每三个测试取一个，取自 commit c719d09ba78c 的 ACVP-Server |
| `cavp/` | NIST 关于 KW 和 KWP 的 CAVP 向量，经 Python 包 cryptography_vectors 50.0.2 转发分发 |
| `botan/` | Botan 关于 KWP 的向量，来自同一个包 |
| `wycheproof/` | Wycheproof 关于 AES-WRAP 和 AES-KWP 的向量，commit 3fa63dd0344a |
| `openssl.vec` | `outside/openssl.py Sp80038f` 用 OpenSSL 3.0.13，其初始值是一个参数，因此可封装任意首半块的字符串 |
| `text.vec` | 标准中的常量、示例和限制 |

没有任何向量接近表 1 的上限。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
