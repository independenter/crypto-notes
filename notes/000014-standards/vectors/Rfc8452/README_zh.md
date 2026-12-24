# RFC 8452 的向量

| 文件 | 来源 |
|---|---|
| `text.vec`, `appendixC.vec` | 第 7 和 8 节以及附录 A 和 C 连同其中间值，以及文本中的常量 |
| `acvp/` | NIST 的 AES-GCM-SIV ACVP 向量，取自 commit c719d09ba78c 的 ACVP-Server |
| `boringssl/` | BoringSSL 的向量，其中多数由作者的参考代码生成，取自 commit 32e349419193 的 `crypto/cipher/test` |
| `botan/` | Botan 的向量，消息至多 1 KiB，取自 commit a473354ff73b 的 `src/tests/data` |
| `openssl/` | OpenSSL 的 AES-GCM-SIV 向量，按 Python 包 cryptography_vectors 50.0.2 的再分发版 |
| `rooterberg/` | Rooterberg 的 AES-GCM-SIV 向量，在 commit d446fbab802c，此处不抽样 |
| `wycheproof/` | Wycheproof 的 AES-GCM-SIV 向量，在 commit 3fa63dd0344a |

没有向量达到 2^36 字节的限制，该限制由定理陈述（`encrypt_eq`、`decrypt_eq_some`）。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；BoringSSL（Apache-2.0）。
