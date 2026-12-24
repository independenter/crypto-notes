# SP 800-90B 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c 的 `gen-val/json-files`：CBC-MAC。关于各派生函数的文件在 SP 800-90A 之下。 |
| `nist/` | NIST 的 SP800-90B_EntropyAssessment 为其样例保存的结果，commit 87c104d0ed4c：初始估计 |
| `lrng/` | LRNG 中的四个截断值，commit ee8cd40e7a65，此处未抽样 |
| `wolfssl/` | wolfSSL 中自适应比例测试的截断值，commit 72c249542e39，此处未抽样：1 至 512 个样例的窗口，H = 1，α = 2^-30 和 2^-38 |
| `jitterentropy.txt`, `jitterentropy/` | jitterentropy-library 在 commit 4e8fe9964d8e：其截断值中的 CRITBINOM 值（使用 511 次试验，低于其 512 的上限），以及带两个健康测试判定结果的时间戳 |
| `libraries.vec` | BoringSSL（32e349419193）和 jitterentropy-library 中的截断值，以及 KeyPair Consulting 的 Theseus 文档中的示例（b425767716b3） |
| `text.vec` | 示例、表 2 和限制，按文本写出 |

此处没有任何外部来源给出关于健全性检查、重启测试或经条件化输出的熵的向量。它们与一个按文本写出的程序比较，该程序按整次运行和整个窗口计数，并以 80 位十进制数字计算。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；jitterentropy-library（BSD-3-Clause OR GPL-2.0-only）；BoringSSL（Apache-2.0）；Theseus（BSD-3-Clause）；SP800-90B_EntropyAssessment（NIST）。
