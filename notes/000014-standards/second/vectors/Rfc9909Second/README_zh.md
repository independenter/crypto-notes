# RFC 9909 第二文本的向量

`tools/key-formats-second.py` 生成这些文件。

| 文件 | 来源 |
|---|---|
| `text.vec` | 正文中的标识符、表 1、附录 C 的密钥以及全部密钥用法位集合 |
| `long.vec` | C.3 的证书。commit c719d09ba78c 的 NIST ACVP 向量：上下文为空的 SLH-DSA-sigGen 用例 |
| `../Pkix/hackathon/`、`../Pkix/pkits/`、`../Pkix/pkilint/`、`../Pkix/boringssl/` | 见[该目录的 README](../../../vectors/Pkix/README.md) |

来源的许可条款：所引文件（各自条款）；BoringSSL（Apache-2.0）；pqc-certificates（IETF Trust，BCP 78）；ACVP-Server（NIST）。
