# SEC 1 第二文本的向量

`tools/nist-curves-second.py` 生成这些文件。该文本的算术较慢，因此在较大的二元域上做点乘的向量很少。

| 文件 | 来源 |
|---|---|
| `text.vec` | 正文中的各表、尺寸与对象标识符，以及 SP 800-186 的种子 |
| `acvp*.vec` | NIST 关于 ECDSA、带协因子 Diffie-Hellman、MQV 与密钥派生函数的 ACVP 向量，部分选取 |
| `cavp.vec` | NIST 关于密钥派生函数与压缩点的 CAVP 向量，来自 cryptography_vectors 50.0.2，部分选取 |
| `wycheproof*.vec` | Wycheproof 关于 P-224、P-256、K-283 和 B-283 的 ECDH 向量，部分选取 |
| `openssl*.vec` | 来自 OpenSSL 3.0.13 的域参数、密钥及其编码，以及改动过的参数 |

ECIES、点的选取或自签名没有已发布的向量。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
