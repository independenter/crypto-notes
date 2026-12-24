# RFC 9380 的向量

| 文件 | 来源 |
|---|---|
| `appendix.txt` | RFC 附录 J 和 K 中的向量 |
| `text.vec` | 2.1、3.1、5.3.1、5.3.4、6.1、6.6.3、6.8.1、7、8、8.10 和 10.7 中条件的两侧 |
| `wycheproof/` | Wycheproof 在 commit 3fa63dd0344a 的 `bls_hash_to_g2_test.json` |
| `denominators.vec` | 由 `denominators.py` 配 cypari 2.5.7 计算 |
| `steps.vec` | `steps.py RFC`：附录 D、F、G 和 I 中带编号步骤的结果，程序从文本读取并运行它们 |
| `go.vec` | 伪随机输入上的套件、扩展器和 Shallue-van de Woestijne 映射，由 `go/` 配 circl 1.6.5 和 gnark-crypto 0.22.0 计算 |
| `rust.vec` | 伪随机输入上的套件，由 `rust/` 的两个程序配 curve25519-dalek 5.1.0、ed448-goldilocks 0.14.0-pre.10，以及 k256、p256、p384 和 p521 0.14.0 计算 |
| `botan/` | Botan 在 commit a473354ff73b 的 `src/tests/data/pubkey/ec_h2c.vec`，以及来自其 `src/build-data/ec_groups.txt` 的五条曲线 |
| `besu/` | EIP-2537 对 BLS12-381 的映射，取自 besu-native 在 commit be1d9669c018 的 `gnark/src/test/resources/` |
| `ethereum/` | Ethereum 的 execution-specs 在 commit c6b189512483 中这些映射的测试里，0、p - 1 和给出恒等元的输入的值 |
| `zkcrypto/` | crate bls12_381 在 commit 24f6b89ce906 中 `test_simple_swu_expected` 的值，连同 G1 的三个例外输入 |
| `constantine/` | Constantine 在 commit fef3be67f903 的 `tests/protocol_hash_to_curve/` 中 Shallue-van de Woestijne 方法的文件 |
| `noble/` | G1 和 G2 中的 BLS 签名，取自 noble-curves 在 commit e7cbec65a639 的 `test/vectors/bls12-381/` |
| `monocypher/` | Monocypher 在 commit cb85237e5c14 的 `tests/gen/vectors/elligator_dir` |

来源的许可条款：所引文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；Botan（BSD-2-Clause）；besu-native（Apache-2.0）；noble-curves（MIT）；Constantine（MIT OR Apache-2.0）；Monocypher（BSD-2-Clause OR CC0-1.0）；execution-specs（CC0-1.0）；bls12_381（MIT OR Apache-2.0）。
