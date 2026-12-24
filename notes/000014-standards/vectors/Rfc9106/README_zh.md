# RFC 9106 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 第 1 到 5 节和 7.2 到 7.4 节 |
| `go.vec` | `go/main.go` 配 golang.org/x/crypto 0.60.0：短盐、多通道、长标签和长段 |
| `pyca/` | Python 包 cryptography_vectors 50.0.2 |
| `phc/` | 设计者对第 5 节输入的追踪，取自 P-H-C/phc-winner-argon2 在 commit f57e61e19229：每趟之后的每个块 |
| `botan/` | Botan 的向量，在 commit a473354ff73b：多种标签长度，至 16 通道和 10 趟。十四个更长的情形被排除 |
| `openssl/` | OpenSSL 向量在 commit 170c90a99158 中的拒绝情形，但不含关于线程和短盐的那些 |
| `recommended.txt` | 第 4 节的两个推荐选项，由 `recommended.py` 配 Python 包 cryptography 51.0.1。第一个需要 3 GB 内存。 |
| `limits.vec` | 输入的范围和索引的小情形，依文本写出 |

来源的许可条款：所引文档（各自的条款）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；OpenSSL（Apache-2.0）；phc-winner-argon2（CC0-1.0 OR Apache-2.0）。
