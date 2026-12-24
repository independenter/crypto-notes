# RFC 9858 第二文本的向量

| 文件 | 来源 |
|---|---|
| `rfc-*.vec` | 附录 A 的四个测试用例，由 `tools/rfc8554-second.py` 生成 |
| `text.vec` | 文本中的示例与表格，由 `tools/rfc8554-second-edges.py` 生成 |
| `../Rfc9858/acvp/` | 第一文本的 ACVP 向量，由 `tools/convert/Rfc9858Second.py` 转换 |
| `bouncycastle.vec` | 全部 16 组 LM-OTS 参数集，以及 2、3、8 层的 HSS，由 `outside/Lms.java` 配合 Bouncy Castle 1.87 生成 |

A.4 的树高为 20。其签名经过验证，其一次性签名被重新生成，但其公钥没有。

来源的许可条款：所引文档（依其自身条款）。
