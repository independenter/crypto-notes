# SEC 1 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | 来自 NIST 的 ACVP-Server（commit c719d09ba78c）的 ECDSA、KAS-ECC 和 ANS X9.63 的 KDF 的 `internalProjection.json` |
| `cavp/` | NIST 关于 ECDSA 和该 KDF 的 CAVP 文件，以及 secp256k1 上的签名，来自 Python 包 cryptography_vectors 50.0.2 |
| `wycheproof/` | Wycheproof，testvectors_v1，commit 3fa63dd0344a |
| `boringssl/` | BoringSSL，commit 32e349419193：点的编码，以及 CAVP 关于带余因子 Diffie-Hellman 的向量 |
| `botan/` | Botan，commit a473354ff73b：密钥恢复 |
| `openssl.vec`, `openssl-long.vec` | `outside/openssl.py` 用 OpenSSL 3.0.13 的输出 |
| `bouncycastle.vec` | ECIES 和 MQV，由 `outside/Schemes.java` 用 Bouncy Castle 1.87 计算 |
| `parameters.vec` | SEC 2 中较大的二进制曲线，由 `outside/parameters.py` 用 OpenSSL 3.0.13 计算 |
| `text.vec` | SEC 1 和 SEC 2 中的值、用 PARI 2.15.4 找到的各未通过一项检查的曲线、由 C.8 中的模块构建的编码，以及 4.1.4、C.1、C.2 和 `Requirements.lean` 中每个条件的用例 |

该标准本身没有向量。对于点的选取、更多的密钥恢复与自签名用例，以及 ECIES 的各选项，`tools/random/Sec1.py` 按文本所述组合外部原语。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；BoringSSL（Apache-2.0）。
