# SP 800-232 第二文本的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `wycheproof/` | Wycheproof 关于 Ascon-AEAD128 的向量，位于 commit 3fa63dd0344a |
| `../Sp800232/` | 设计者的已知答案与 OpenSSL 的向量 |
| `text.vec` | 正文中的各表与各图，以及各域的末端 |

没有已发布的向量使用轮数不是 8 或 12 的置换。随机向量对每个轮数各有一个，用 Python 的整数计算。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；OpenSSL（Apache-2.0）；ascon-c（CC0-1.0）。
