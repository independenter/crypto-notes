# RFC 7914 的向量

| 文件 | 来源 |
|---|---|
| `text.vec`, `long/`, `fast/` | 第 8 到 13 节。文本没有给出第 13 节加密所用的密钥，它是打印出的派生密钥下的解密结果。 |
| `pyca/` | Python 包 cryptography_vectors 50.0.2 中一个加密的私钥 |
| `botan/` | Botan 的向量，在 commit a473354ff73b：r 至 64，p 至 128 |
| `scrypt-js/` | ricmoo/scrypt-js 在 commit 3f106c1ba13a 的向量：长的口令和盐 |
| `rooterberg/` | Rooterberg 的 scrypt 向量以及按第 7 节加密的密钥的向量，在 commit d446fbab802c，此处不抽样。在被损坏的密钥中，外层结构完好的那些作为拒绝情形运行 |
| `limits.vec` | 参数范围、建议与拒绝，依文本写出 |

每一行 N = 2^20 的情形需要约 3 GiB 内存。

来源的许可条款：所引文档（各自的条款）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；scrypt-js（MIT）。
