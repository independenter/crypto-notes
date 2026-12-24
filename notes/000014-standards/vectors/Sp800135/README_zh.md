# SP 800-135 的向量

| 文件 | 来源 |
|---|---|
| `text.vec`, `long/text.vec` | RFC 2246、2631、3414、3711、4251、4253 和 6188 中的示例，以及紧邻各要求边界的值 |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c，IKE 的每四个测试取一个 |
| `nss/` | 来自 NSS 在 commit 5192d65b7ad0，此处未抽样：NIST 关于 IKE 和 TLS 的 CAVP 文件，以及其对 RFC 2409 附录 B 和 IKEv1 的 `KEYMAT` 的测试 |
| `openssl/` | OpenSSL 在 commit 170c90a99158 的向量，含 CAVP 关于 SSH 的向量和 32 位的 SRTCP 索引。文本未要求的拒绝情形被省去。 |
| `botan/` | Botan 关于 TLS 各 PRF 的向量，commit a473354ff73b |
| `limits.vec`, `long/limits.vec` | 长度、速率与宽度的限制，由 `limits.py` 从文本计算 |

ANS X9.63 的向量在 SEC 1 之下运行。MD5 的一行带有它所需的摘要，由 Python 的 hashlib 计算。

在 NIST 的文件中，IKE 中不是整数字节的 HMAC 密钥以零填充（[ACVP issue 907](https://github.com/usnistgov/ACVP/issues/907)），转换器也照做。ANS X9.42 中 OtherInfo 的字段把其八位字节紧跟在标签和长度之后（[ACVP-Server issue 291](https://github.com/usnistgov/ACVP-Server/issues/291)），因此这些测试运行的是 `KM` 而非 `KEK`。不给出速率的 SRTP 群被省去。

不带计数器的 SP 800-108 测试可用于 `P_hash` 和 IKEv1 的 `KEYMAT`。此处没有任何外部来源拥有 `Ke` 或 `childKeys` 的向量。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Botan（BSD-2-Clause）；OpenSSL（Apache-2.0）。
