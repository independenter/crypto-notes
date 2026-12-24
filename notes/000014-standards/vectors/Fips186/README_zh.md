# FIPS 186-5 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | B.5 的示例、表 A.2 和 B.1、来自 NIST 的 SHA-3 ACVP 向量的四个最后不满一个八位组的消息，以及 `Requirements.lean` 中每一边界两侧的用例 |
| `acvp/` | NIST 的 ACVP-Server 的 RSA-KeyGen 文件夹的 `internalProjection.json`，commit c719d09ba78c |
| `wycheproof/` | Wycheproof，testvectors_v1，commit 3fa63dd0344a |
| `cctv/` | 来自 C2SP 的 CCTV 的 RSA 素数候选，commit b88c4b206254 |
| `boringssl/` | BoringSSL，commit 32e349419193：Miller-Rabin 的轮数、逆元，以及在给定哈希值上的 ECDSA |
| `botan/` | Botan，commit a473354ff73b：素数与伪素数、Jacobi 符号、平方、逆元，以及在给定哈希值上的 ECDSA |

来自 ACVP、CAVP、Wycheproof、RSA Laboratories 和 CCTV 的 RSA、ECDSA 和 EdDSA 签名向量从其他文档的文件夹中读取，如 `sources.tsv` 所列。

ANSI X9.31 和 SP 800-106 的随机化哈希的 ACVP 用例被跳过，签名的编码相关的用例也是如此。FIPS 186-4 的密钥生成向量原样通过。CCTV 的 Ed25519 签名按 RFC 8032 运行。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；RSA Laboratories（未声明）；BoringSSL（Apache-2.0）；CCTV ed25519（BSD-3-Clause）；CCTV keygen（0BSD OR CC0-1.0）。
