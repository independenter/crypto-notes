# RFC 8032 第二文本的向量

| 文件 | 来源 |
|---|---|
| `rfc.vec` | 第 7 节的 21 个向量，由 `tools/convert/Rfc8032Second.py` 生成 |
| `edges.vec` | 更正 7031 的输入、空上下文以及每个域的末端 |
| `acvp.vec` | commit c719d09ba78c 的 NIST ACVP 向量：EDDSA-SigGen 每隔三个取一个，以及全部 EDDSA-SigVer |
| `wycheproof.vec` | commit 3fa63dd0344a 的 Wycheproof：`ed25519_test.json` 与 `ed448_test.json` |

CCTV 的签名取自 `vectors/Rfc8032/`。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；CCTV ed25519（BSD-3-Clause）。
