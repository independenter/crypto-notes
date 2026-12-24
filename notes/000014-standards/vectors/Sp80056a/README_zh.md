# SP 800-56A 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | 来自 NIST 的 ACVP-Server（commit c719d09ba78c）的 KAS-ECC、KAS-FFC、KAS-KC 和 safePrimes 的 `internalProjection.json` |
| `cavp/` | NIST 关于 dhStatic 和静态统一模型的 CAVP 文件，以及 RFC 5114 的示例，来自 Python 包 cryptography_vectors 50.0.2 |
| `../Sec1/` | 关于 ECDH 的文件 |
| `bouncycastle-*.vec` | `outside/Agreement.java` 用 Bouncy Castle 1.87 的输出 |
| `text.vec` | 文本中的示例和表格，以及紧邻其边界的值 |

较早版本的文件使用第 3 版没有的曲线、参数大小和一个测试消息。它们在同一批方案上运行，在不容许部分验证之处做完整验证。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
