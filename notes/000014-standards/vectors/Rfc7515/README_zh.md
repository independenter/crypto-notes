# RFC 7515 的向量

| 文件 | 来源 |
|---|---|
| `appendices.json` | 附录 A、B、C 和 E 中的值 |
| `jwcrypto.json` | 由 `../Rfc7516/outside/jwcrypto_vectors.py` 配合 Python 包 jwcrypto 1.6.1 计算 |
| `wycheproof/` | Wycheproof，commit 3fa63dd0344a |

签名的随机值用私钥恢复，因此创建也运行于这些文件。Wycheproof 的用例 367 和 370 与有效的用例 357 是同一个串（[issue 236](https://github.com/C2SP/wycheproof/issues/236)），按有效运行。依赖 RFC 7517、有缺陷的密钥生成器或某个库的 base64 解码器的用例被排除。`tools/convert/Rfc7515.py` 列出它们。在无效用例中，应用只接受密钥的 "alg"。

来源的许可条款：所引用的文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）。
