# SP 800-38B 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 标准中的示例和常量、其边界处的用例，以及 RFC 4493 中的子密钥 |
| `nist/` | 2005 年版中 AES 和 TDEA 的示例，经 Python 包 cryptography_vectors 50.0.2 转发分发 |
| `acvp/` | NIST 的 ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `wycheproof/` | Wycheproof 关于 AES-CMAC 的向量，commit 3fa63dd0344a |

Wycheproof 中带 AES 不接受的密钥的用例被省去。TDEA 以一张表进入，同 SP 800-38A。

这些来源没有一个给出在字节内部结束的消息上的 CMAC。随机向量在 Python 中构造最后一块，并用外部的 CBC 链接各块。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；NIST 的示例（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
