# FIPS 198-1 的向量

| 文件 | 来源 |
|---|---|
| `../Rfc2104/` | 已发表的 HMAC 向量 |
| `truncated.vec` | RFC 2202 和 RFC 4231 的截断测试用例 |
| `text.vec` | 对 RFC 2202 的一个测试用例和 `limits.vec` 的各行做的验证 |
| `limits.vec` | 长度界限和表 1 的示例，以及最后不满一字节的文本，由 `limits.py` 配合 Perl 的 Digest::SHA 6.04 从文本计算 |

这里没有外部来源给出对最后不满一字节的文本或密钥的 HMAC。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）。
