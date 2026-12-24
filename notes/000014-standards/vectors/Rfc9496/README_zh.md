# RFC 9496 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | RFC 中的示例，以及由 A.1 和 B.1 得出的四个倍数和 |
| `rust.vec` | 伪随机输入上的派生、解码和群运算，由 `rust/` 配 crates curve25519-dalek 5.1.0 和 ed448-goldilocks 0.14.0-pre.10 计算 |
| `libsodium.vec` | [libsodium](https://github.com/jedisct1/libsodium) 在 commit 640f9c142f6f 的 `test/default/core_ristretto255.c` 中该 RFC 未列出的唯一被拒绝的编码 |
| `curve25519-voi.vec` | [curve25519-voi](https://github.com/oasisprotocol/curve25519-voi) 在 commit 91a58be5f96f 的 `curve/ristretto_test.go` 中 MAP 的值，它取自 `ristretto.sage` |
| `fastcrypto/` | [fastcrypto](https://github.com/MystenLabs/fastcrypto) 在 commit a7e883038d2d 的 `fastcrypto/src/tests/ristretto255_tests.rs` 中的值：SHA-512 摘要的派生，以及 0、p 和 2^256 附近哪些字符串可解码 |
| `circl/` | [CIRCL](https://github.com/cloudflare/circl) 在 commit c8c168a539c9（pull request 115）的 `group/decaf448/testdata/decafv1.0_vectors.json`：decaf448 中的倍数 |

来源的许可条款：所引文档（各自的条款）；libsodium（ISC）；CIRCL（BSD-3-Clause）；curve25519-voi（BSD-3-Clause）；fastcrypto（Apache-2.0）。
