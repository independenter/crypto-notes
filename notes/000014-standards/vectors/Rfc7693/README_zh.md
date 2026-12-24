# RFC 7693 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 文本中的表格、示例和追踪，以及附录 E 自测的两个结果，其输入字符串由 `appendix/run.sh` 打印 |
| `appendix.vec` | 附录 C 和 D 的 C 代码，由 `appendix/run.sh` 运行：发生进位或回绕的计数器下的 G、F |
| `go.vec` | `go/main.go` 配 golang.org/x/crypto 0.60.0：计数器发生进位或回绕的已保存状态下的摘要 |
| `pyca/` | Python 包 cryptography_vectors 50.0.2 |
| `blake2/` | 设计者的已知答案，取自 BLAKE2/BLAKE2 在 commit ed1974ea8343，覆盖带密钥与不带密钥的 BLAKE2b 和 BLAKE2s |
| `botan/` | Botan 的向量，在 commit a473354ff73b：1 到 64 字节的摘要 |
| `openssl/` | OpenSSL 的向量，在 commit 170c90a99158，含对过长摘要的拒绝。带盐或带个性化字符串的情形被排除在外 |
| `million.txt` | 一百万个 "a"，由 `million.py` 用 Python 的 hashlib 生成 |
| `limits.vec` | 长度限制和填充，依文本写出 |

来源的许可条款：所引文档（各自的条款）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；OpenSSL（Apache-2.0）；BLAKE2（CC0-1.0）。
