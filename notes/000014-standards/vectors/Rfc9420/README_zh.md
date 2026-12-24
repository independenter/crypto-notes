# RFC 9420 的向量

除三个长度和它的图之外，该 RFC 没有测试向量。

| 文件 | 来源 |
|---|---|
| `text.vec` | RFC 中的示例，以及每个要求两侧的值。表 15 树中的密钥是随机的。 |
| `mlswg/*.json` | 工作组的文件：[mlswg/mls-implementations](https://github.com/mlswg/mls-implementations) 在 commit 66e31c5 的 `test-vectors` 文件夹，覆盖七个密码套件的每个情形，此处不抽样 |
| `mlspp/*.json` | 由 mlspp（D++ 10.1.6 所含的副本）经 `mlspp/generate.cpp` 计算，格式相同 |

这些行遵循工作组为每个文件列出的步骤。转换器加入拒绝情形：改动一位的消息、密文和签名内容，以及多一个或少一个字节的编码。

在 `mlspp/passive-client.json` 中，一组 mlspp 客户端经过随机操作，向量给出一个成员所收到的东西。对另一个方向，`tools/random/Rfc9420.py` 创建必须与定义逐字节相等的 Commit 和 Welcome 消息，`generate verify` 让 mlspp 处理它们。

`mlspp/` 中四个最长的文件，保留了程序输出中覆盖每个密码套件的一部分。`mlspp/tree-validation.json` 的树中，套件 1 到 6 的那些也被验证。

来源的许可条款：所引文档（各自的条款）。
