# RFC 9497 的向量

| 文件 | 来源 |
|---|---|
| `appendix.txt` | RFC 的附录 A |
| `noble.vec`, `noble-weierstrass.vec` | 至多三个输入的批次下三个协议的运行，以及改动后的消息，由 `noble/` 配 npm 包 @noble/curves 2.4.0 计算。第二个文件有 P-256、P-384 和 P-521 的行。 |
| `text.vec` | 文本用文字陈述的每个条件两侧的情形 |
| `swift-crypto/` | [swift-crypto](https://github.com/apple/swift-crypto) 在 commit c6588776c402 的 `OPRFVectors-edgecases.json`。六个证明错误的情形被使用；另外六个是附录 A 的示例，只是期望输出不同。 |
| `libsodium/` | [libsodium](https://github.com/jedisct1/libsodium) 在 commit 640f9c142f6f 的 `test/default/core_ristretto255_h2c.c` 中 `test_data` 的值 |

来源的许可条款：所引文档（各自的条款）；libsodium（ISC）；swift-crypto（Apache-2.0）。
