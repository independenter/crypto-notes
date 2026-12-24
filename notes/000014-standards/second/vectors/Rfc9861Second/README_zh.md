# RFC 9861 第二文本的向量

| 文件 | 来源 |
|---|---|
| `rfc-*.vec` | 第 5 节的 67 个向量，每个既针对正文的定义也针对伪代码，由 `tools/rfc9861-second.py` 生成 |
| `text.vec`、`edges.vec` | 文本中的示例，以及各定义域的端点 |
| `steps.vec`、`kp.vec` | 来自 FIPS 202 的向量：NIST 在 30 位上的示例，以及 KECCAK-p[1600, 12] |
| `pycryptodome.vec` | 配合 PyCryptodome 4.6.0 运行 `tools/random/Rfc9861Second.py 9861 8`，其 KT128 行保留前两行 |
| `noble.vec` | 配合 @noble/hashes 2.4.0 运行 `noble.mjs`：分块的端点、KT256、HopMAC 与各默认值 |
| `../Rfc9861/noble-hashes/`、`vdaf/` | 第一文本的 noble-hashes 与 VDAF 草案的文件 |

该 RFC 没有 HopMAC 的向量。

来源的许可条款：所引文档（依其自身条款）；NIST 的示例（NIST）；noble-hashes（MIT）。
