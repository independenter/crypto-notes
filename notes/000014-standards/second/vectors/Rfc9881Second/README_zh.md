# RFC 9881 第二文本的向量

`tools/key-formats-second.py` 写出这些文件。

| 文件 | 来源 |
|---|---|
| `text.vec` | 附录 C 的密钥及其变体、表 2，以及全部几组密钥用途（key usage）位 |
| `long.vec` | C.3 的证书。Wycheproof 在 commit 3fa63dd0344a：`mldsa_*_sign_seed` 与 `mldsa_44_verify` |
| `../Pkix/hackathon/`、`../Pkix/pkits/`、`../Pkix/pkilint/`、`../Pkix/zlint/`、`../Pkix/boringssl/` | 见[那里的 README](../../../vectors/Pkix/README.md) |

来源的许可条款：所引文档（依其自身条款）；BoringSSL（Apache-2.0）；pqc-certificates（IETF Trust，BCP 78）；ZLint（Apache-2.0）；pkilint（MIT）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）。
