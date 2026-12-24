# SP 800-186 第二文本的向量

`tools/nist-curves-second.py` 生成这些文件。该文本的算术较慢，因此在较大的二元域上做点乘的向量很少。

| 文件 | 来源 |
|---|---|
| `text.vec` | 正文以另一种形式打印的数值、其种子、换算行与示例 |
| `maps.vec` | 附录 B 的映射作用于基点的倍点，各自在 Python 中于其所在曲线上计算 |
| `openssl.vec` | OpenSSL 3.0.13 中二元曲线的参数 |
| `acvp*.vec` | NIST 关于 ECDSA 密钥生成与验证、EdDSA 密钥验证及带协因子 Diffie-Hellman 的 ACVP 向量，部分选取 |

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）。
