# RFC 5480 第二文本的向量

这些文件由 `tools/key-formats-second.py` 生成。

| 文件 | 来源 |
|---|---|
| `text.vec` | 正文中的标识符、类型与各表，以及全部密钥用法位集合 |
| `signatures.vec` | commit 3fa63dd0344a 的 Wycheproof：来自 `ecdsa_secp384r1_sha384_test.json` 的签名 |
| `published.vec` | commit c719d09ba78c 的 NIST ACVP 向量：来自 ECDSA-KeyVer 的每条曲线三个密钥。commit 3fa63dd0344a 的 Wycheproof：来自 `ecdh_secp256r1`、`ecdh_secp521r1` 和 `ecdh_sect283k1` 的公钥 |

来源的许可条款：所引文件（各自条款）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；ACVP-Server（NIST）。
