# RFC 8391 第二文本的向量

该 RFC 没有测试向量。

| 文件 | 来源 |
|---|---|
| `edges.vec` | 2.6 的示例、表 1 与表 6，以及每个域的末端 |
| `rfc9802.vec` | RFC 9802 附录 B 与 C 中的自签名证书 |
| `registry.vec` | 配合 Bouncy Castle 1.87 运行的 `Xmss.java registry` |
| `small.vec` | `Xmss.java sign 1 2 0 3 2 2 0 2 3 2 0 4 4 2 0 1 1 4 2 7 3 6 3 38` |
| `large.vec` | `Xmss.java sign 1 10 0 700 2 10 0 3 3 10 0 1024 4 10 0 513 1 20 4 1100 1 20 2 2 4 40 8 33 2 60 12 5 3 60 6 1` 的输出行中可验证或使用 SHA-256 的那些 |
| `judged.vec` | `tools/random/Rfc8391Second.py candidates`，每个参数集一个签名，由 `Xmss.java judge` 判定 |
| `../Rfc8391/` | Botan 与 liboqs 文件中的判定结果 |

高度为 16 或 20 的树不生成密钥，只运行验证。

对于 `judged.vec` 与 `large.vec`，保留程序输出中随机选取的一部分。

来源的许可条款：所引文件（各自条款）。
