# SP 800-185 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `wycheproof/` | Wycheproof 关于 KMAC 的向量，commit 3fa63dd0344a |
| `botan/`, `openssl/` | Botan 关于 cSHAKE 和 KMAC 的向量（commit a473354ff73b），以及 OpenSSL 关于 KMAC 的向量（commit 170c90a99158）。OpenSSL 自身对长度的限制被省去 |
| `rooterberg/` | Rooterberg 关于带定制字符串的 KMAC 的向量，commit d446fbab802c，此处未抽样 |
| `examples.vec` | NIST 的示例：TupleHash、TupleHashXOF 和 ParallelHashXOF 的来自样例文本，其余按 Rust crate tiny-keccak 2.0.2 的测试给出 |
| `noble.vec` | 由 `noble/` 用 JavaScript 包 @noble/hashes 2.4.0 计算：在块末尾或紧邻块末尾结束的字符串、空的元组与字符串、1 至 337 字节的块大小 |
| `bits.vec` | 来自 `tools/random/Sp800185.py 185 2`（用 PyCryptodome 4.6.0）的关于任意位数比特字符串的行 |
| `text.vec` | 标准中的示例、3.2、3.4、7.2 和 8.4 的条件，以及表 1 的设置，用 PyCryptodome |

ACVP 文件对在字节内部结束的字符串使用了它们自己的两种约定，相关用例经一个适配器运行。

- **KMAC，1600 个用例中的 1203 个。** 在字节内部结束的密钥以整字节进入 `bytepad`，其最后的比特位于最后一个字节的顶端，而 4.3 把零放在它们之后。这些用例在 cSHAKE、`bytepad` 和各编码上以该形式的密钥运行（[ACVP-Server issue 352](https://github.com/usnistgov/ACVP-Server/issues/352)）。这些末位比特为零的另外 188 个用例在 KMAC 本身上运行。
- **ParallelHash，404 个用例中的 73 个。** 第 1 步的 len(X)/8 向下取整，因此若前面有完整的块，最后的一至七个比特就不进入任何块。这些用例在去掉那些比特的消息上运行（[issue 440](https://github.com/usnistgov/ACVP-Server/issues/440)）。

除这 188 个密钥之外，没有任何遵循文本的外部来源拥有在字节内部结束的密钥、函数名、定制字符串或元组的字符串、短于一个字节的 ParallelHash 末块，或附录 B。这些的向量来自一份 Python 转写，其中只有 Keccak 来自外部。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；Botan（BSD-2-Clause）；NIST 的示例（NIST）；tiny-keccak（CC0-1.0）；OpenSSL（Apache-2.0）。
