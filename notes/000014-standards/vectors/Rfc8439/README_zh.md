# RFC 8439 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 文本中的示例、状态、参数和测试向量 |
| `limits.vec` | 长度、块、填充和 nonce 来源上的限制，依文本写出 |
| `wycheproof/` | Wycheproof 的 ChaCha20-Poly1305 向量，在 commit 3fa63dd0344a，以及块计数器末端的 ChaCha20 向量，在 commit a3d5d1423f25，不含 XChaCha20 的情形 |
| `pyca/` | BoringSSL 和 OpenSSL 的向量，按 Python 包 cryptography_vectors 50.0.2 的再分发版 |
| `boringssl/` | BoringSSL，commit 32e349419193 的 `crypto/poly1305/poly1305_tests.txt`：长输入和进位链 |

来源的许可条款：所引文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；BoringSSL（Apache-2.0）。
