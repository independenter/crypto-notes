# SP 800-38A 第二文本的向量

| 文件 | 来源 |
|---|---|
| `edges.vec` | B.1 的示例，以及各域的末端 |
| `../Sp80038a/`、`sample/` | 第一文本运行的 CBC、CFB 与 CTR 已发布向量，以及大文件的一个样本 |

一条 CTR 向量通过其明文与密文之和来检验计数器块。CFB1 与 CFB8 的 Monte Carlo 测试每十轮有一轮以 1000 个分段的消息运行。没有任何已发布向量在 AES 下使用 1、8、128 之外的段长、使用块的末尾位之外的部分块，或使用消息 nonce。PyCryptodome 在整字节上给出这些情形，其余随机向量则按文字描述构造。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
