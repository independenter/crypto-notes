# FIPS 180-4 的向量

| 文件 | 来源 |
|---|---|
| `cavp/` | NIST 面向字节处理的 SHA-1 和 SHA-2 的 CAVP 向量，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c：任意比特数的消息和 Monte Carlo 测试。不运行 1 到 8 GiB 的消息。 |
| `rfc6234.vec`, `million.txt` | RFC 6234 第 8.5 节的测试：十五个最后不满一字节的消息，以及一百万个 “a” |
| `text.vec` | 标准中的示例 |
| `perl.vec` | `tools/random/Fips180.py 180 30 \| grep ^SHA \| grep -vE 'schedule\|f-K'` 配合 Digest::SHA 6.04：任意比特数、来自任意哈希值的单块、SHA-512/t |

这里没有外部来源给出 t 不是 224 和 256 的 SHA-512/t。对这些向量，Digest::SHA 从脚本给出的初始值计算 SHA-512。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
