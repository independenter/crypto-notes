# RFC 6979 的向量

| 文件 | 来源 |
|---|---|
| `text.vec`, `text-long.vec` | A.1 及其中间值，以及全部 A.2（格式 `rfc6979-text`）按曲线大小划分的内容，还有 2.1、3.5 和 3.6 各条件的用例，以及由哈希值得到签名的用例 |
| `acvp/` | NIST 的确定性 ECDSA ACVP 向量，commit c719d09ba78c，不含对消息做随机化的那些群 |
| `cavp/` | NIST 的 FIPS 186-3 的 CAVP 文件 SigGen.txt，其中给出 k，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `cctv/` | C2SP 的 CCTV 的 `RFC6979/README.md`，commit b88c4b206254，未在此采样：一个在 P-256 上 k 的第一个候选超出范围的消息 |
| `java.vec` | 由 A.3 的示例代码产生的签名，通过 `java/Lines.java` 在 OpenJDK 21 上调用 |
| `ecdsa.vec` | `tools/random/Rfc6979.py 6979 20 ecdsa` 配合 Python 包 ecdsa 0.19.2：小到 r 或 s 可能为零的曲线，以及附加数据 |

该文档没有给出曲线，曲线取自 SP 800-186。这里没有外部来源给出长度不同于密钥的秘密数据，或测试能达到其上限的哈希函数。这些行由随机脚本按 3.2 的步骤写出。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
