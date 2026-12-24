# RFC 7253 的向量

| 文件 | 来源 |
|---|---|
| `text.vec`, `iterated.txt` | 附录 A，以及文本中的示例、常数和界限 |
| `openssl/` | OpenSSL 的 OCB 向量，以及 ocb-test-vectors 的更长 nonce 的向量，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `rooterberg/` | Rooterberg 的三种密钥和标签长度、两种 nonce 长度的 OCB 向量，commit d446fbab802c，未在此采样 |
| `go-crypto.vec` | commit 7537b30ff8aa 的 ProtonMail/go-crypto 测试中的随机向量 |

这里没有外部来源给出对最后不满一字节的串的 OCB，或标签少于 64 比特的 OCB。随机向量用一个基于外部 AES 的短 Python 函数得到这些，并将其与外部的字节级 OCB 实现比较。

来源的许可条款：所引用的文档（各自的条款）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；ProtonMail/go-crypto（BSD-3-Clause）。
