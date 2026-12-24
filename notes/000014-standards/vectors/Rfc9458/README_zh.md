# RFC 9458 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 附录 A、ASCII 的范围、第 4.3 到 4.6 节和第 9 节的字符串、图 2 中的范围，以及各要求两侧的行 |
| `quiche.json` | [QUICHE](https://github.com/google/quiche) 在 commit 0687d6457df8 测试中的值：AES-256-GCM 的请求和响应、被拒绝的请求、配置及其集合。不带长度前缀的集合，以及因缺乏受支持算法的拒绝，被排除在外。 |

这些文件有两个密码套件，都用 X25519 和 HKDF-SHA256。对其余的，有 `tools/random/Rfc9458.py`，它从外部库取得 HPKE 和原语，并按同样的文本组合它们。

来源的许可条款：所引文档（各自的条款）；QUICHE（BSD-3-Clause）。
