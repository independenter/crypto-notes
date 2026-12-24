# RFC 9858 的向量

| 文件 | 来源 |
|---|---|
| `text.vec`, `text-long.vec`, `text-tall.vec` | 附录 A：验证，以及私钥所给出的内容 |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c |
| `java-short.vec`, `java-long.vec` | Bouncy Castle 1.87，经 `../Rfc8554/java/Vectors.java` |
| `limits.vec` | 2.1 的示例与各个注册表 |

整棵树构建到高度 10。A.4 中高度 20 的树，构建到最多 2^11 个叶子的子树。

`java-long.vec` 只保留程序输出的随机一部分。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）。
