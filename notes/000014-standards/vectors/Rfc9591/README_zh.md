# RFC 9591 的向量

| 文件 | 来源 |
|---|---|
| `appendix.txt` | RFC 的附录 E |
| `text.vec` | 4.1、5 到 6、7.6 和 C 中条件的两侧 |
| `noble.vec`, `noble-weierstrass.vec` | 至多五个参与者的密钥生成、签名和验证，由 `noble/` 配 npm 包 @noble/curves 2.4.0 计算。第二个文件有 P-256 和 secp256k1 的行。 |
| `zcash/` | [ZcashFoundation/frost](https://github.com/ZcashFoundation/frost) 在 commit 0966bd1529aa 的 `frost-*/tests/helpers` 中的文件：3 个和 257 个参与者的签名、元素和标量，以及 `vectors_dkg.json` 中秘密的分享，即附录 C 的分享 |
| `../Rfc8032/cctv/` | [CCTV](https://github.com/C2SP/CCTV) 在 commit b88c4b206254 的 `ed25519/ed25519vectors.json`。期望结果按 6.1 从其标志得出：一个元素是规范的且没有低阶分量，验证乘以余因子。 |

来源的许可条款：所引文档（各自的条款）；ZcashFoundation/frost（MIT OR Apache-2.0）；CCTV ed25519（BSD-3-Clause）。
