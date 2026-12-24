# RFC 9807 的向量

| 文件 | 来源 |
|---|---|
| `appendix.txt` | RFC 的附录 C |
| `text.vec` | 3.1、5、6.1、6.3.2.2、7、8、9.2 和 B.1 中条件的两侧 |
| `argon2id.vec` | 一次登录的最后一步，以及两个使用 Argon2id 的配置的各一个 `Stretch` 值，取自 `tools/random/Rfc9807.py 1 1 Argon2id` 的两行。每个需要 3 GB 内存。 |
| `opaque-ke/` | [opaque-ke](https://github.com/facebook/opaque-ke) 在 commit bc588b149ecc 的 `src/tests/full_test_vectors.rs` 常量中 `TRIPLE_DH` 的 20 个向量：四个 OPRF 各配五个群。源码从群取得密钥交换的哈希函数，种子与私钥等长。在两个哈希函数不同之处，密钥交换被省去；对 P-384 和 P-521，从 Nseed 字节派生密钥对的步骤也被省去。 |
| `hofmann/` | [hofmann-elimination](https://github.com/codeheadsystems/hofmann-elimination) 在 commit 8cce0ec9b0e5 的 `OpaqueCrossImplVectorsTest.java` 中的常量：P-384、P-521 和 ristretto255 的运行，以及同一文件预期拒绝的改动后的消息 |

附录和最后两个来源的 KSF 都是恒等映射。对第 7 节的 KSF、更多的拒绝情形、4.1.2 的重复、不带口令的备份（10.13）以及 B.1，只有 `tools/random/Rfc9807.py`，它遵循同样的文本。

来源的许可条款：所引文档（各自的条款）；opaque-ke（MIT OR Apache-2.0）；hofmann-elimination（Apache-2.0）。
