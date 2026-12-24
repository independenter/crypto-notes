# SP 800-227 的向量

该出版物没有测试向量。

| 文件 | 来源 |
|---|---|
| `text.vec` | 表 1、要求与失败情形，按文本写出 |
| `acvp/KAS-KC-Sp800-56.json` | NIST 关于 SP 800-56A 和 56B 中密钥确认的 ACVP 文件，用于其在给定数据上的 CMAC 与 KMAC 标签 |
| `../Fips203/acvp/` | NIST 关于 ML-KEM 的 ACVP 文件 |
| `../Sec1/acvp/`, `../Sp80056b/acvp/` | NIST 关于 ECDH-KEM 与 RSASVE-KEM 之下各方案的 ACVP 用例 |
| `../Sp80056c/acvp/` | NIST 关于不带计数器的单步派生的 ACVP 文件，即带级联的式 (15) |
| `boringssl/xwing_tests.txt` | BoringSSL 在 commit 32e349419193 的 `crypto/evp/test`：X-Wing，4.6 的示例，作为 4.6.1 的复合 KEM |

`tools/random/Sp800227.py` 将各 MAC 算法、ECDH-KEM 和 ML-KEM 与外部实现比较。其余构造和协议没有外部实现，它从文本的行文计算它们。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；BoringSSL（Apache-2.0）。
