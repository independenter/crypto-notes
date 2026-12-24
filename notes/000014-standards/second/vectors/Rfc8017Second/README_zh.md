# RFC 8017 第二文本的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 9.2 与附录 C 中印出的编码，由 `tools/rfc8017-second.py` 生成 |
| `openssl.vec` | 来自 OpenSSL 3.0.13 的对象标识符，由同一工具生成 |
| `edges.vec` | 拒绝情形与每个域的末端，依据正文和 X.690 写出，由同一工具生成 |
| `wycheproof/` | Wycheproof，commit 3fa63dd0344a，含三个三素数密钥 |
| `rsalabs/`、`cavp/` | RSA Laboratories 的 PKCS #1 向量与 NIST 的 FIPS 186-2 向量，来自 Python 包 cryptography_vectors 50.0.2 |

已发布的密钥中素数不超过三个。随机向量最多有七个素数，来自 OpenSSL 的最多五个。

来源的许可条款：所引文件（各自条款）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；RSA Laboratories（未声明）。
