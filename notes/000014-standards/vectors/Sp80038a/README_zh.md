# SP 800-38A 的向量

| 文件 | 来源 |
|---|---|
| `appendixF.txt`, `text.vec` | 标准中的示例，以及其边界处的用例 |
| `acvp/` | NIST 的 ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `cavp/`, `tdes/` | NIST 关于 AES 和 TDEA 各模式的 CAVP 向量，经 Python 包 cryptography_vectors 50.0.2 转发分发 |
| `rfc3686/` | RFC 3686 的示例，来自同一个包 |
| `wycheproof/` | Wycheproof 关于 AES-CBC 的向量，commit 3fa63dd0344a |

Wycheproof 中带错误填充的用例被省去，因为该填充不在标准中。

64 位块的密码以一张表进入。转换器找出用例所需的输入块，由外部实现给出输出块。附录 F 的示例也以其印刷的块作为该密码运行，这检验了每种模式的输入块。Monte Carlo 循环属于验证系统，放在运行器里。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
