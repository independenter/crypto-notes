# RFC 9578 的向量

| 文件 | 来源 |
|---|---|
| `appendix.txt` | RFC 的附录 A |
| `text.vec` | 第 4 节、表 2 和 RFC 9577 中名称上条件的两侧，以及第 8 节的条目 |
| `token-key.txt` | RFC 第 4 节中的示例 |
| `structures.txt` | RFC 9577 附录 A.1 的向量 1 到 5 |
| `noble.vec` | 0x0001 类型令牌的签发，以及改动后的消息，由 `noble/` 配 npm 包 @noble/curves 2.4.0 的 VOPRF 计算 |
| `privacypass/` | raphaelrobert/privacypass 在 commit 2aa62401c633 的 `tests/kat_vectors` 中的文件，由该 Rust 库、pat-go 和 privacypass-ts 制作。对由后来一个 draft 定义的批次，逐个取 0x0001 和 0x0002 类型的请求、响应和令牌，不带覆盖整个批次的证明 |

来源的许可条款：所引文档（各自的条款）；raphaelrobert/privacypass（MIT）。
