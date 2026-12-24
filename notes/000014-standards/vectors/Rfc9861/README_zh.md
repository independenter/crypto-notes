# RFC 9861 的向量

| 文件 | 来源 |
|---|---|
| `section5.txt` | RFC 的第 5 节。每个向量都在第 2 节和第 3 节的定义上运行；除输入超过一兆字节的八个之外，其余也在附录 A 的定义上运行。其中默认 `D` 或 `C` 的再以省略该参数的方式运行，并作为 k12-256 和 k12-512 运行，短的再经表 3 的值运行 |
| `text.vec` | 1.1 和 3.3 中的示例、作为第 4 节 MAC 读取的第 5 节向量，以及紧邻表 3 和第 7 节各值的值 |
| `../Fips202/examples/sha3-256_msg30.txt` | NIST 示例的中间值，用于 A.1 中一轮的各个部分 |
| `noble.vec` | 由 `noble/` 用 JavaScript 包 @noble/hashes 2.4.0 计算：最后 1 至 12 轮、位于块与块尾端处的长度、被拒绝的域分隔字节、HopMAC |
| `pycryptodome.vec` | `tools/random/Rfc9861.py 9861 12 \| grep -E '^(A\.)?(KT\|Turbo)'`，用 PyCryptodome 4.6.0：随机输入，以及 168 和 136 字节以外的速率 |
| `noble-hashes/` | noble-hashes 在 commit 494876cb25c9 的 `test/vectors/sha3-addons.json.gz` 中 KT128 的用例 |
| `vdaf/` | VDAF 草案 cfrg/draft-irtf-cfrg-vdaf 在 commit e1d1e1c3854a 的 `test_vec/XofTurboShake128.json` |

该 RFC 没有关于 HopMAC 的向量，在任何 TurboSHAKE 调用中也没有域分隔字节位于块末尾的向量。

来源的许可条款：所引文档（各自的条款）；noble-hashes（MIT）；draft-irtf-cfrg-vdaf（IETF Trust, BCP 78）。
