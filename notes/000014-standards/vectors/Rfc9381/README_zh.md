# RFC 9381 的向量

| 文件 | 来源 |
|---|---|
| `appendix.txt` | RFC 的附录 A 和 B |
| `text.vec` | 3.1、3.2 和 7.10 中条件的两侧，以及 7.2 和 7.3 的级别 |
| `go.vec` | `go/main.go` 配 curve25519-voi 在 commit 1f23a7beb09a：ECVRF-EDWARDS25519-SHA512-ELL2，含改动的证明、未约减的字符串和带有小阶分量的点 |
| `go/torsion.txt` | 最后一类的输入，由 `tools/random/Rfc9381.py` 的 `forge` 制作 |
| `ark/` | davxy/ark-vrf 的 ECVRF-P256-SHA256-TAI：tag v0.2.2 的 `data/vectors/secp256r1_sha-256_tai_ietf.json`（空盐），以及 commit 6b07f6fbd1ae 的 `data/secp256_sha256_tai_ietf_vectors.json`。覆盖附加数据的证明是该库的一个扩展，应被拒绝 |
| `akd/` | facebook/akd 在 commit 43a60ccf7dfd 的 ECVRF-EDWARDS25519-SHA512-TAI：`examples/src/test_vectors` 中的文件，以及 `examples/src/fixture_generator/examples` 中那些文件的互不相同的 `ValueState` 记录。输入是 BLAKE3 摘要，由转换器计算，文件给出每个输出的另一半 |
| `cardano/` | IntersectMBO/cardano-base 在 commit 0e09588551fc 的 `cardano-crypto-praos/test_vectors` 中的 ECVRF-EDWARDS25519-SHA512-ELL2。这些证明以 U 和 V 代替 c |

对 ECVRF-P256-SHA256-SSWU 和 RSA 上的三个密码套件，唯一的外部值是附录中的那些。它们的拒绝情形和盐、ECVRF-EDWARDS25519-SHA512-TAI 的拒绝情形和盐，以及 5.4.1.1 中循环的末尾，只由 `tools/random/Rfc9381.py` 检验，它遵循同样的文本。

来源的许可条款：所引文档（各自的条款）；facebook/akd（MIT OR Apache-2.0）；ark-vrf（MIT）；cardano-base（Apache-2.0）。
