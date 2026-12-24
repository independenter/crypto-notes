# RFC 9846 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 文本中的示例、常量和表格，以及其要求两侧的行 |
| `hello.vec` | 2 至 4.3 中进一步要求两侧的行，按文本写出；以及一次使用 RFC 7748 密钥的交换 |
| `rfc8448.vec` | RFC 8448 的五条轨迹。其 RSA 签名的盐值用公钥恢复 |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c：密钥调度 |
| `openssl.vec` | `tools/random/Rfc9846.py 9846 110` 的行：与 OpenSSL 3.5.9 的握手，以及来自 Python 包 cryptography 50.0.2 的签名。服务器的秘密每次运行都是新的，因此重跑会得到不同的行 |
| `pyopenssl.vec` | 导出器，由 `pyopenssl/` 用 pyOpenSSL 26.4.0（OpenSSL 4.0.3）计算 |
| `captures/illustrated*.txt` | *The Illustrated TLS 1.3 Connection* 两个版本的记录、密钥日志和客户端密钥，来自 syncsynchalt/illustrated-tls13 在 commit 67adca03a49e |
| `captures/wolfssl.txt` | wolfSSL 的 `scripts/sniffer-tls13-{dh-resume,ecc-resume,x25519-resume,hrr}.pcap` 的十一个连接，服务器密钥来自 `certs/statickeys`，commit 72c249542e39，此处未抽样：三个群和三个套件、客户端证书、恢复以及一次 HelloRetryRequest。X25519 密钥按字节反序给出 |
| `captures/wireshark.txt`, `scapy.txt` | Wireshark 在 commit 81a166b3fcbf 的 `tls13-rfc8446.pcap`，含早期数据；以及 Scapy 在 commit 996b3d6e5629 的 `tls_nss_example.pcap`，均带密钥日志，此处未抽样 |
| `../Rfc9001/captures/` | QUIC 连接中的握手 |
| `botan/` | Botan 在 commit a473354ff73b 的 `src/tests/data`：记录层、Hello 消息和扩展。依赖连接状态或更早版本的用例被省去 |
| `openssl/` | OpenSSL 在 commit 170c90a99158 的 `evpkdf_tls13_kdf.txt`：带中间值的 ACVP 密钥调度 |
| `mbedtls/` | Mbed TLS 在 commit 597f3930559b 的 `test_suite_ssl.data` 中的导出器。标签为空的那个被省去 |
| `tls-attacker.vec` | TLS-Attacker 在 commit 5ab7d3d6a0a8 的 `RecordAEADCipherTest` 中 CCM 和 CCM_8 之下的记录，其 4 字节 IV 以零填充 |
| `limits.vec` | 长度限制与拒绝情形，按文本写出 |

Wycheproof 关于 ECDH、X25519、X448、ECDSA、EdDSA、RSA 签名和 CCM 的向量从其他文档的目录中读取。

`captures/` 中的文件以十六进制给出记录。转换器恢复任何密钥日志都给不出的秘密、密钥与明文，而捕获的记录、Finished 消息、签名和 binder 是预期结果。

此处没有任何外部来源拥有 PSK 与密码套件在哈希函数上不同的 binder。

来源的许可条款：所引文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；Botan（BSD-2-Clause）；OpenSSL（Apache-2.0）；illustrated-tls13（MIT）；Mbed TLS（Apache-2.0 OR GPL-2.0-or-later）；TLS-Attacker（Apache-2.0）。
