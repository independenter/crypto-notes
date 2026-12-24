# FIPS 204 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ML-DSA ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `wycheproof/` | commit 3fa63dd0344a 的 Wycheproof。六个用例期望签名者拒绝 s₁ 或 s₂ 超出范围的密钥，而标准并未如此要求，故将其排除在外。 |
| `kat/` | 确定性 ML-DSA 的已知答案，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `boringssl/` | BoringSSL 的 `crypto/mldsa` 中的文件，commit 32e349419193：来自其他 ACVP 运行的密钥和签名 |
| `cctv/` | C2SP 的 CCTV 的 `ML-DSA/accumulated/README.md` 中的累积向量，commit b88c4b206254，未在此采样：对 100 或 10,000 个密钥和签名各取一个摘要，以及一个针对 ℤ_q 的每个元素运行 7.4 的函数。`accumulated-10000.vec` 需要一个多小时的处理时间，不在任何 `sources.tsv` 集合中 |
| `text.vec` | 标准中的值 |

这里没有任何已发表的向量对最后不满一字节的消息签名。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；BoringSSL（Apache-2.0）。
