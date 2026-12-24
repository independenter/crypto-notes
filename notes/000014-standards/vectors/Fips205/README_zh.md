# FIPS 205 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | SLH-DSA-keyGen、-sigGen 和 -sigVer 的 `internalProjection.json`，版本 FIPS205 和 FIPS205-tr1，来自 NIST 的 ACVP-Server，commit c719d09ba78c |
| `boringssl/` | BoringSSL 的 `crypto/slhdsa` 中的文件，commit 32e349419193：其他 ACVP 运行，以及 BoringSSL 的两个 pre-hash 签名 |
| `botan/` | Botan 的 `src/tests/data/pubkey` 中以这些名字结尾于 `.vec` 的文件，commit a473354ff73b：密钥和签名，以及来自 SPHINCS+ 3.1 参考代码的 WOTS+ 和 FORS 值 |
| `circl.txt` | 在伪随机输入上的密钥和签名，由 `go/` 配合 Cloudflare 的 CIRCL 1.6.5 计算 |
| `text.vec` | 标准中的值 |

生成的签名通过其 SHA-256 摘要比较。版本 FIPS205-tr1 还测试标准未列出的六个参数集，取 `d = 1` 且 `lg_w` 为 2 或 3。对它们验证签名，这测试了远离 `lg_w = 4` 处的定义；但不生成它们的密钥和签名，因为每个都需要超过 10^8 次哈希。这些文件不给出这些参数集的值，`tools/convert/Fips205.py` 中的值是有效签名可验证的那些。标准未印出的八个 pre-hash 函数的 OID 以同样的方式确认。

WOTS+ 在 SPHINCS+ 3.1 中相同，FORS 的差异在于读取索引的方式（附录 A），因此转换器重排消息的比特。`slh_dsa.txt` 中的随机化签名不带其随机数，故被排除。这里没有外部来源给出其他中间值，因此 `tools/random/Fips205.py` 在小树上以另一种形式计算内部函数。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；Botan（BSD-2-Clause）；BoringSSL（Apache-2.0）。
