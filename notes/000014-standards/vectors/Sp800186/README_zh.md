# SP 800-186 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | 来自 NIST 的 ACVP-Server（commit c719d09ba78c）的 ECDSA-KeyGen 和 ECDSA-KeyVer 的 `internalProjection.json` |
| `cavp/` | NIST 关于 ECDSA 密钥的 CAVP 文件，以及由 OpenSSL 压缩的点，来自 Python 包 cryptography_vectors 50.0.2 |
| `wycheproof/` | Wycheproof，testvectors_v1，commit 3fa63dd0344a |
| `boringssl/` | BoringSSL，commit 32e349419193：基点的倍点与平方根 |
| `botan/` | Botan，commit a473354ff73b：平方根 |
| `bouncycastle.vec` | G.2，由 `outside/Koblitz.java` 用 Bouncy Castle 1.87 计算 |
| `text.vec`, `orders.vec`, `matrices.vec` | 标准、FIPS 186-4 和 SEC 2 中的值，以及 2.1、2.2、3、B.1、C.1、E.3、G.2 和 H 中每个条件的用例 |

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；BoringSSL（Apache-2.0）。
