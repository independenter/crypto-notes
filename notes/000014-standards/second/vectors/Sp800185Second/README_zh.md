# SP 800-185 第二文本的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 正文中的示例，以及各域的末端 |
| `examples.vec` | NIST 关于 KMAC 与 TupleHash 的示例（同 PyCryptodome 4.6.0 的测试），以及 TupleHashXOF 与 ParallelHashXOF 示例中的第一个 |
| `acvp.vec`、`acvp-monte.vec` | NIST 的 ACVP 向量（ACVP-Server，commit c719d09ba78c），经 `tools/convert/Sp800185Second.py`：每五个短用例取一个，以及 Monte Carlo 测试 |
| `wycheproof.vec` | Wycheproof 关于 KMAC 的向量（commit 3fa63dd0344a）每三个取一个 |
| `pycryptodome.vec` | `tools/random/Sp800185Second.py 185 8`，使用 OpenSSL 3.0.13 与 PyCryptodome 4.6.0 |

ACVP、Wycheproof、Botan、OpenSSL 与 Rooterberg 的完整文件从第一文本的向量读取。ACVP 中 KMAC 密钥不以整字节结束的用例（1600 个中的 1391 个），或 ParallelHash 最后一个块不足一个字节的用例，均被略去。

此处运行的任何外部用例，其密钥、名称、定制字符串或元组成员均不为非整字节，其 ParallelHash 的最后一个块也不短于一个字节。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；NIST 的示例（NIST）；PyCryptodome（BSD-2-Clause AND Unlicense AND MIT）。
