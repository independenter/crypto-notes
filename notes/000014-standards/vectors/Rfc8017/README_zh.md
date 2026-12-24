# RFC 8017 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 7.1.1、9.2 和附录 C 中的值，以及第 6 到 9 节、A.2 和 B.1 的要求与建议的种种情形 |
| `laboratories/` | RSA Laboratories 的 PKCS #1 v1.5 和 v2.1 向量，以及其格式的 OAEP 向量，取自 Python 包 cryptography_vectors 50.0.2 |
| `cavp/` | NIST 的 FIPS 186-2 和 186-3 的 CAVP 文件，取自同一个包 |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c，RSA 和 KTS-IFC 文件夹的 `internalProjection.json` |
| `wycheproof/` | Wycheproof，testvectors_v1，commit 3fa63dd0344a |
| `boringssl/` | BoringSSL，commit 32e349419193：密钥、对哈希值的签名、拒绝情形和最小公倍数 |
| `openssl.vec` | 对象标识符、最多四个素数的密钥和 OAEP 参数，由 `outside/openssl.py` 配 OpenSSL 3.0.13 |
| `limits.vec` | 限制与拒绝，依文本和 `clauses.tsv` 中的读法写出 |

ANSI X9.31、随机化哈希和关联数据的 ACVP 情形被跳过。NIST 的原语拒绝代表元 0、1 和 n - 1，而 RFC 8017 接受它们。BoringSSL 关于其自身接口和算法选择的情形被跳过。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；RSA Laboratories（未声明）；BoringSSL（Apache-2.0）。
