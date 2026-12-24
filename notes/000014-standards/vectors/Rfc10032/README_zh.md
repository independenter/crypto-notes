# RFC 10032 的向量

| 文件 | 来源 |
|---|---|
| `appendixA.txt` | 该 RFC 的附录 A |
| `wycheproof/` | Wycheproof 的 AEGIS-128L 和 AEGIS-256 向量，commit 3fa63dd0344a |
| `text.vec` | 文本中的常数、参数、表格和界限 |
| `libaegis.vec` | 全部六种算法的两个标签、其流和 MAC，由 `outside/aegis.rs` 配合 Rust crate aegis 0.9.20 计算 |
| `zig.vec` | 同上，但只对流，由 `outside/aegis.zig` 配合 Zig 0.17.1 计算 |
| `libsodium/` | commit 640f9c142f6f 的 libsodium 中 `test/default/aead_aegis128l.c` 和 `aead_aegis256.c` 的值 |

这里没有外部来源含有不是整字节的串、1、2 和 4 之外的次数，或 9.1.2 的构造。对这些，只有遵循同一文本的 `tools/random/Rfc10032.py`。

来源的许可条款：所引用的文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；libsodium（ISC）。
