# RFC 7748 的向量

| 文件 | 来源 |
|---|---|
| `text.vec`, `iterated.vec`, `million.vec` | RFC 中的参数和示例，以及第 3 和 5 节各条件的两侧。`million.vec` 需要一个多小时，不在任何 `sources.tsv` 集合中 |
| `wycheproof/` | Wycheproof 在 commit 3fa63dd0344a 的 `x25519_test.json` 和 `x448_test.json` |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c |
| `pari.vec` | `tools/random/Rfc7748.py 7748 60` 配 cypari 2.5.7，不含重复的行以及 X25519 和 X448 的行：小素数上的梯和附录 A |

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）。
