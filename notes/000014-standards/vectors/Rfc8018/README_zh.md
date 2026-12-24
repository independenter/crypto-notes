# RFC 8018 的向量

| 文件 | 来源 |
|---|---|
| `pyca/` | RFC 6070 的向量和加密的私钥，取自 Python 包 cryptography_vectors 50.0.2 |
| `wycheproof/`, `../Sp80038a/wycheproof/` | Wycheproof，testvectors_v1，commit 3fa63dd0344a |
| `../Sp800132/acvp/` | NIST 的 PBKDF 向量 |
| `rfc9879.vec` | RFC 9879 附录 A 的 PKCS #12 文件中的代码、消息和标识符 |
| `openssl.vec` | 对象标识符，由 `outside/openssl.py` 配 OpenSSL 3.0.13 |
| `limits.vec` | 限制与拒绝，依文本写出 |

该文档本身没有向量。MD2、MD5、DES、Triple DES 和 RC2 以其值的表格形式进入，取自 PyCryptodome。这里没有任何外部来源有 RC5-CBC-Pad。

来源的许可条款：所引文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
