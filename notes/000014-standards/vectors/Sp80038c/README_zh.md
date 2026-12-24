# SP 800-38C 的向量

| 文件 | 来源 |
|---|---|
| `cavp/` | NIST 关于 CCM 的 CAVP 向量，经 Python 包 cryptography_vectors 50.0.2 转发分发 |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c：CCM，以及带 ECMA-368 输入的 CCM |
| `wycheproof/` | Wycheproof 关于 AES-CCM 的向量，commit 3fa63dd0344a |
| `text.vec`, `example4.txt` | 标准中的示例及其中间值，以及其中的限制 |
| `long.txt` | A.1 和 A.2.2 边界处的输入，由 `long.py` 用 Python 包 cryptography 51.0.1 和 PyCryptodome 4.6.0 计算 |

没有任何来源给出 2^32 个八位字节或更多的关联数据，其编码单独测试。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
