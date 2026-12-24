# SP 800-90A 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c 的 `gen-val/json-files`：三种机制，以及 SP 800-90B 所用的各派生函数 |
| `nss/` | NIST 关于 Hash_DRBG 的 CAVP 文件，其中一个带工作状态，经 NSS 在 commit 5192d65b7ad0 转发分发，此处未抽样 |
| `openssl/`, `botan/` | OpenSSL 所给出的三种机制的 CAVP 向量（commit 170c90a99158），以及 Botan 所给出的带重播种的 HMAC_DRBG 的 CAVP 向量（commit a473354ff73b） |
| `boringssl/` | BoringSSL 关于带派生函数的 CTR_DRBG 的向量，commit 32e349419193 |
| `openssl.vec` | OpenSSL 3.0.13，由 `ONLY_OPENSSL=1 tools/random/Sp80090a.py 7 24` |
| `text.vec` | 表格、限制和示例，按文本写出 |

该库没有 TDEA。它的向量在该密码的输入输出表上运行，该表由转换器构造，因为它们是唯一发布的短计数字段发生回绕的向量。

此处没有任何外部来源给出第 9 节的状态、11.4.2 的错误状态、A.5 的方法或附录 B 的示例。它们与一个按文本写出的程序比较，第 9 节和附录 B 另外被证明与之一致。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Botan（BSD-2-Clause）；BoringSSL（Apache-2.0）；OpenSSL（Apache-2.0）。
