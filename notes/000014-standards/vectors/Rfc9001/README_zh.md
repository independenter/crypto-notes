# RFC 9001 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 附录 A、5.4.2 中的示例、5.8 中的常量、RFC 9000 附录 A.3 中的示例，以及各要求两侧的行 |
| `aioquic.vec` | `tools/random/Rfc9001.py 9001 24` 配 Python 包 aioquic 1.7.2 |
| `captures/illustrated.txt` | *The Illustrated QUIC Connection* 的数据报、密钥日志和客户端密钥，取自 syncsynchalt/illustrated-quic 在 commit 31dcbbed01c7 |
| `captures/openssl.txt` | OpenSSL 在 commit 170c90a99158 的 `test/quic_record_test.c` 中真实连接的分组及其秘密：三个套件，以及密钥更新 |
| `captures/wireshark.txt` | Wireshark 在 commit 81a166b3fcbf 的 `test/captures` 中带密钥日志的连接，此处不抽样：`quic_decrypt_coverage`（十三个中的四个）、`quic_pn_reorder`、`quic-double-retry`、`quic_0rtt_server_cid`、`quic-with-secrets`（十二个数据报）、`quic_migration_zero_length_cid`、`quic-fragmented-handshakes` |
| `captures/zeek.txt` | Zeek 在 commit cb5b30b4b73c 的 `testing/btest/Traces/quic` 中连接的首批数据报：带 Retry 和 0-RTT 的 quic-go、Chromium、curl 和 Firefox。它们没有密钥日志，所以读取 Initial 和 Retry 分组 |
| `limits.vec` | 长度和使用上的限制，依文本写出 |

`captures/` 中的文件以十六进制给出 UDP 载荷。转换器恢复密钥、头部和载荷，被捕获的分组就是期望结果。

这里没有任何外部来源有用 AEAD_AES_128_CCM 保护的分组。那些行从文本计算。

来源的许可条款：所引文档（各自的条款）；OpenSSL（Apache-2.0）；Zeek（BSD-3-Clause，其中两个捕获按其 attribution.txt 的许可使用）；illustrated-quic（MIT）。
