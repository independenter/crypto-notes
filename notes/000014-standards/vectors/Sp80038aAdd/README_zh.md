# SP 800-38A 增编的向量

| 文件 | 来源 |
|---|---|
| `acvp/`, `block.vec` | NIST 的 ACVP 向量，来自 commit c719d09ba78c 的 ACVP-Server |
| `rfc3962.vec` | RFC 3962 中密文窃取的示例，即增编对 CBC-CS3 的引用 |

增编没有示例。NIST 的向量的消息为 128 至 65536 比特。在 6236 个单块用例中，除两个之外都有零 IV，在零 IV 下 CBC 与 ECB 给出相同的结果。这两个在 `block.vec` 中。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）。
