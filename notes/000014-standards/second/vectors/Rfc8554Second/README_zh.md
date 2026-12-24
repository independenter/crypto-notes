# RFC 8554 第二文本的向量

| 文件 | 来源 |
|---|---|
| `rfc-*.vec` | 附录 F 的两个测试用例，由 `tools/rfc8554-second.py` 生成 |
| `text.vec` | 文本中的示例、表格及其点名的拒绝情形，由 `tools/rfc8554-second-edges.py` 生成 |
| `../Rfc8554/` | Botan、liboqs 与 TF-PSA-Crypto 文件中的判定结果 |

Bouncy Castle 1.87 对 `text.vec` 中的 HSS 签名给出相同的判定。其自带的向量与 RFC 9858 的向量放在一起。

来源的许可条款：所引文档（依其自身条款）。
