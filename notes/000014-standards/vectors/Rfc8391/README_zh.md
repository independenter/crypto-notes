# RFC 8391 的向量

该 RFC 没有测试向量。`make/` 用 Bouncy Castle 1.87 和 Botan 2.19.3 写出前四个文件。

| 文件 | 来源 |
|---|---|
| `small.vec` | Bouncy Castle 对低矮树的密钥和签名，以及它对两个签名的判定 |
| `sets.vec` | 44 个参数集中每个各一个随机索引处的签名，以及损坏的签名，带有 Bouncy Castle 的判定，对 XMSS 还有 Botan 的判定。签名由 `tools/random/Rfc8391.py` 在路径以外的节点为随机的树上组装。 |
| `keys.vec` | Bouncy Castle 对高度至 10 的树的密钥和签名，以及它接受的高索引处的签名 |
| `botan.vec` | Botan 对高度 10 的密钥和签名 |
| `text.vec` | RFC 中的示例、表格和要求 |
| `rfc9802.vec` | RFC 9802 附录 B 和 C 中的自签名证书 |
| `botan/` | randombit/botan 在 commit a473354ff73b 的测试数据：RFC 作者的参考代码生成的密钥对和签名、Botan 自己的签名，以及损坏的签名 |
| `liboqs/` | open-quantum-safe/liboqs 在 commit b1cbbb105ca2 的已知答案，其实现派生自同一份参考代码 |
| `limits.vec` | 越界索引和错误长度，依文本写出。两个库都拒绝 2^h 或更大的索引，而文本没有这样做。 |

参考代码用 SP 800-208 的 `PRFkeygen` 派生 WOTS+ 密钥，运行器对这些文件也如此。XMSS-SHAKE_10_512 的密钥对未构建，因为它耗时很长。对更高的树，文件给出 `r` 和索引 0 的 WOTS+ 签名。

密钥的生成和签名的制作只对高度至 10 的树进行。算法 15 的循环对至 4 的 h 运行，对更大的参数集则采用延迟密钥生成。这里没有任何外部来源有 w = 4 或给出中间值，所以 `tools/random/Rfc8391.py` 从文本的行文中计算它们。

`keys.vec` 和 `sets.vec` 中，程序输出的随机一部分被保留。

来源的许可条款：所引文档（各自的条款）；Botan（BSD-2-Clause）；liboqs（MIT）。
