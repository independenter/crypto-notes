# RFC 2104 的向量

| 文件 | 来源 |
|---|---|
| `rfc/` | RFC 2202（SHA-1）和 RFC 4231 的测试用例，由 Python 包 cryptography_vectors 50.0.2 再分发 |
| `truncated.vec` | 同样这些 RFC 的截断测试用例 |
| `wycheproof/` | Wycheproof，commit 3fa63dd0344a |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c |
| `text.vec` | 附录中的向量（MD5）、3 和 5 的长度，以及在 RFC 2202 的一个测试用例上运行各具名函数 |
| `table.vec` | RFC 2202（MD5）、RFC 2286（RIPEMD-160）和 Wycheproof（SM3） |
| `limits.vec` | 长度界限，依据定义写出 |

对 MD5、RIPEMD-160 和 SM3，每行都附带它所需的摘要，由 Python 的 hashlib 计算。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
