# RFC 10032 第二文本的向量

| 文件 | 来源 |
|---|---|
| `rfc.vec` | 附录 A，由 `tools/rfc10032-second.py` 生成 |
| `wycheproof/` | Wycheproof 的 AEGIS-128L 与 AEGIS-256 向量，commit 3fa63dd0344a |
| `text.vec` | 正文中的常数与各表，以及每个域的末端 |
| `../Rfc10032/libsodium/` | libsodium 对第一文本给出的数值 |

已发布的向量中没有在字节边界内结束的字符串、次数不为 2 或 4 的情形，也没有不带 nonce 的流。随机向量具备这些，使用 Python 的整数计算。

来源的许可条款：所引文件（各自条款）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）。
