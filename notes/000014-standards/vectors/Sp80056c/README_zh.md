# SP 800-56C 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c |
| `../Rfc5869/` | 来自 ACVP 和 Wycheproof 的 HKDF 向量，在两步方法上运行 |
| `../Fips202/`, `../Sp800185/` | ACVP 关于 SHA-3 和 KMAC 的向量，按 3.1 的比特顺序运行 |
| `text.vec` | 表 1 至 5 和长度限制，按文本写出 |

该标准没有示例。不带计数器的 ACVP 变体不在文本中，其向量只测试辅助函数。NIST 的两步向量只用反馈模式的 HMAC，因此 AES-CMAC 和其他模式与随机向量中组合的外部函数比较。对在字节内部结束的字符串，唯一的外部来源就是 SHA-3 和 KMAC 自身的向量。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）。
