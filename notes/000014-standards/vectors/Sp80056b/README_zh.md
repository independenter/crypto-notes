# SP 800-56B 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | 来自 NIST 的 ACVP-Server（commit c719d09ba78c）的 KAS-IFC 和 KAS-IFC-SSC 的 `internalProjection.json` |
| `../Rfc8017/`, `../Fips186/`, `../Sp80056a/` | 关于 KTS-IFC、解密原语、密钥生成、OAEP 和密钥确认的文件 |
| `openssl.vec` | `outside/openssl.py` 用 OpenSSL 3.0.13 的输出 |
| `text.vec` | 文本中的表格，以及紧邻其边界的值 |

NIST 文件中的每个密钥也都经过验证。NIST 的文件在 FixedInfo 中把密文或 nonce 放在一方的标识符之后，而在 KTS-OAEP 的附加输入中只放标识符。OpenSSL 对安全强度的估计只在它封顶该值（7680 和 15360 比特）或以更低精度取整的长度上不予采纳。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；RSA Laboratories（未声明）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
