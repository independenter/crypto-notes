# SP 800-108 第二文本的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 分段与界限，依据正文写出 |
| `acvp.vec` | NIST 的 KDF-1.0 和 KDF-KMAC-Sp800-108r1（ACVP-Server，commit c719d09ba78c）中均匀间隔的行 |
| `cavp.vec` | NIST 关于计数器模式的 CAVP 向量中均匀间隔的行，由 Python 包 cryptography_vectors 50.0.2 再分发 |

完整文件从第一文本的目录读取，不含 Triple DES 的用例。此处没有任何外部来源提供针对密钥控制、计数器回绕或输入在字节中间结束的防范用例。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
