# FIPS 202 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 在任意比特数上的 SHA-3 和 SHAKE ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server。不运行 GB 级的用例。除 SHAKE 1.0 的输出外，这些文件把最后一个不完整字节的比特放在其高位，转换器把它们移到 B.1 所在的位置（[ACVP issue 1627](https://github.com/usnistgov/ACVP/issues/1627)） |
| `cavp/` | NIST 面向字节处理的 SHA-3 和 SHAKE 的 CAVP 向量，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `cavp-bits/` | NIST 面向比特处理的 SHA-3 和 SHAKE 的 CAVP 向量（不含长消息），由 damaki/libkeccak 在 commit 4b7174fccbf5 再分发 |
| `xkcp/` | 设计者的向量，来自 commit 79847d2922ff 的 XKCP：宽度 200 到 1600 的 KECCAK-f 的每个步映射和轮常数、海绵的轨迹，以及 SHA-3、SHAKE 和宽度 200、400、800 的六种海绵的 0 到 2047 比特的消息 |
| `botan/` | Botan 的 KECCAK[c] 向量，commit a473354ff73b |
| `rooterberg/` | Rooterberg 的 RawSHAKE 向量，commit d446fbab802c，未在此采样 |
| `examples/sha3-*.txt` | NIST 两个带中间值示例的文本，消息为 30 和 1630 比特 |
| `examples/bit-shake256.txt` | Keccak 团队的两个已知答案，消息为 7 和 2047 比特，来自 Digest-SHA3 1.05 |
| `text.vec` | 标准中的示例、由标准推算的一些值，以及标准不接纳的参数 |
| `widths.vec` | 每个宽度下的 KECCAK-p 和 KECCAK 族，由 `widths/` 配合 Rust crate keccak 0.1.6 的轮函数计算 |
| `pycryptodome.vec` | `tools/random/Fips202.py 202 30 \| grep -vE '^(Alternate\|B \|rc )\|-bytes\| x 0 0 '` 配合 PyCryptodome 4.6.0：最后不满一字节的消息、其他容量、12 轮 |

这里没有外部来源给出多于 12 + 2l 轮的 KECCAK-p（轮索引为负）、或宽度低于 200 的海绵。对这些，`widths/` 提供轮常数和海绵本身。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；Botan（BSD-2-Clause）；NIST 的示例（NIST）；XKCP（CC0-1.0）；libkeccak（BSD-3-Clause）；Digest-SHA3（Artistic-1.0-Perl OR GPL-1.0-or-later）。
