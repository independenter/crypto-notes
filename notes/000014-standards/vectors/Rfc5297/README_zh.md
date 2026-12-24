# RFC 5297 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 附录 A 的示例及其中间值，以及文本中的常数和界限 |
| `openssl/` | OpenSSL 的 AES-SIV 向量，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `botan/` | Botan 的 AES-SIV 向量，其中多数来自 cryptomator/siv-mode，较长的密钥用 NIST 的示例，来自 commit a473354ff73b 的 `src/tests/data` |
| `rooterberg/` | Rooterberg 的带 nonce、不带 nonce、不带关联数据的 AES-SIV 向量，commit d446fbab802c，未在此采样 |
| `wycheproof/` | Wycheproof 的带 nonce 和不带 nonce 的 AES-SIV 向量，commit 3fa63dd0344a |

这里没有外部来源给出对最后不满一字节的串的 SIV，或没有串时的 S2V。随机向量用一个基于外部 AES 的短 Python 函数得到这些，并将其与外部的字节级 SIV 实现比较。

来源的许可条款：所引用的文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）。
