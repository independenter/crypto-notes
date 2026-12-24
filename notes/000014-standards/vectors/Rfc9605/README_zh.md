# RFC 9605 的向量

| 文件 | 来源 |
|---|---|
| `appendixC.txt` | RFC 的附录 C |
| `rfc10079.txt` | RFC 10079 的附录 A.2，其三个套件是 4.5.1 的构造配 AES-256 和 SHA-512 |
| `text.vec` | 表 1 和 2、图 9，以及每个要求两侧的值。派生密钥用 Python 的 `hmac` 计算 |
| `sframe.vec` | 由 `outside/sframe.rs` 配 Rust crates sframe 2.1.0、hkdf 0.13.0 和 sha2 0.11.3 计算 |
| `cisco/` | cisco/sframe 在 commit 6a37f061f4ed 的 `test/test-vectors.json`。其在附录 C 之外的三个向量就是 RFC 10079 的那些 |

该 RFC 和这些 crates 都没有给出第 5.1 节的 ratchet 和第 5.2 节的 epoch 的值。对这些只有 `text.vec` 和 `tools/random/Rfc9605.py` 中的那些，它们遵循同样的文本。

来源的许可条款：所引文档（各自的条款）；cisco/sframe（BSD-2-Clause）。
