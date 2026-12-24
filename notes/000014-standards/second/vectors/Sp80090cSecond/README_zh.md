# SP 800-90C 第二文本的向量

| 文件 | 来源 |
|---|---|
| `acvp.vec` | 每组中最短的测试，覆盖 ctrDRBG、hashDRBG 和 hmacDRBG（SP800-90Ar1）以及三个调节组件，来自 NIST 的 ACVP-Server 的 `internalProjection.json`，commit c719d09ba78c，格式为 `second-rbg2-first` 和 `second-conditioning-first` |
| `../Sp80090a/acvp/` | 这些 DRBG 和推导函数的全部测试 |
| `scripts.vec` | `tools/random/Sp80090cSecond.py 90 12 limit`：各构造、附录 B 和 2^17 比特的界限 |
| `edges.vec` | 文本中的表格、插图和示例 |

这里没有外部来源给出这些构造的向量。对一个 DRBG 的测试可作为对 RBG2 的测试。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）。
