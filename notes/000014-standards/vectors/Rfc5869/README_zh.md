# RFC 5869 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 附录 A，以及 3.1 和 3.3 的建议 |
| `wycheproof/` | Wycheproof，commit 3fa63dd0344a |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c：SP 800-56C 的 HKDF 测试 |
| `generated.vec` | 来自 Python 包 cryptography_vectors 50.0.2 的 1200 八位组输出 |
| `limits.vec` | 长度界限，依据文本写出 |

这里没有外部来源拒绝少于 HashLen 个八位组的 PRK。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
