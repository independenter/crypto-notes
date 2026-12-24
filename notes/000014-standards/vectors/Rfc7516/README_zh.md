# RFC 7516 的向量

| 文件 | 来源 |
|---|---|
| `appendices.json` | 附录 A 和 B 中的值 |
| `rfc7517.json` | RFC 7517 附录 A、B 和 C 中的值，不含 C.7（erratum 6907） |
| `jwcrypto.json` | 由 `outside/jwcrypto_vectors.py` 使用 Python 包 jwcrypto 1.6.1 计算 |
| `wycheproof/` | Wycheproof，commit 3fa63dd0344a |

这里没有任何外部来源覆盖被替换的 CEK、在 "enc" 上不一致的接收方或第 9 节。对这些只有 `tools/random/Rfc7516.py`，它遵循同样的文本。

来源的许可条款：所引文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）。
