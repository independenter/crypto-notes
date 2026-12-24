# SP 800-90A 第二文本的向量

| 文件 | 来源 |
|---|---|
| `acvp.vec` | 每个原语与每种重新播种方式各一个测试，来自 NIST 的 ACVP-Server（commit c719d09ba78c）中 SP800-90Ar1 的 ctrDRBG、hashDRBG 与 hmacDRBG 的 `internalProjection.json`，格式为 `acvp-drbg-second-one` |
| `../Sp80090a/` | `acvp/`、`nss/`、`openssl/`、`botan/` 与 `boringssl/` 中关于 AES 与各散列函数的全部测试 |
| `openssl.vec` | `openssl.py`，使用 OpenSSL 3.0.13：空输入与短输入，以及在块中间结束的输出 |
| `scripts.vec` | `tools/random/Sp80090aSecond.py 90 4`，使用 cryptography 51.0.1：状态、句柄、计数器与附录 B |
| `edges.vec` | 各表中的界限与正文中的示例 |

此处没有任何外部来源提供关于状态、错误状态、A.5 或附录 B 的向量。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）。
