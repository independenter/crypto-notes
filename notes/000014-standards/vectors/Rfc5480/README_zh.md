# RFC 5480 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 附录 A 的标识符和注记、第 4 节的表格，以及第 3 节关于该扩展所有取值的规则 |
| `openssl.vec` | 十五条曲线上的密钥以及 DSA 和 Diffie-Hellman 的参数，由 `outside/openssl.py` 配合 OpenSSL 3.0.13 |
| `cryptography.vec` | Python 包 cryptography_vectors 50.0.2 |
| `limits.vec` | 界限与拒绝，依据文本写出 |
| `sample/` | `../Sec1/wycheproof/` 的行 |
| `../Pkix/pkilint/`, `../Pkix/zlint/` | 见[那里的 README](../Pkix/README.md) |

在 Wycheproof 的可接受用例中，不是 DER、有显式参数或低阶点的那些被拒绝。

来源的许可条款：所引用的文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；ZLint（Apache-2.0）；pkilint（MIT）。
