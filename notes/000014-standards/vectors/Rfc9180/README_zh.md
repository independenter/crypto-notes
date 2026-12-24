# RFC 9180 的向量

| 文件 | 来源 |
|---|---|
| `appendix-short.json`, `appendix-long.json` | 附录 A，按下文文件的格式 |
| `erratum-7121.vec` | [erratum 7121](https://www.rfc-editor.org/errata/eid7121) 的 X25519 被钳位的密钥 |
| `cfrg/test-vectors.json` | 附录 A 所引的文件，取自 Python 包 cryptography_vectors 50.0.2 |
| `text.vec` | RFC 中的表格、X25519 和 X448 私钥检查的两侧，以及文本对输入的每个条件的两侧 |
| `limits.vec` | 小 KDF 限制处的输入，从 RFC 中的标签数出 |
| `go.vec` | `outside/hpke.go` 配 Go 1.27.5 的输出。其开头几行处理一个经搜索找到的输入，其上 P-256 的第一个候选被拒绝 |
| `wycheproof/` | Wycheproof 基础模式下 X25519 的文件，在 commit c0cfeee06548。BoringSSL 有相同的文件 |
| `botan/hpke.vec` | Botan 在 commit a473354ff73b 的 `src/tests/data/pubkey/hpke.vec`，P-384 的参数集，它们是用 OpenSSL 3.6.4 计算的 |
| `boringssl/` | BoringSSL，commit 32e349419193：`crypto/hpke/` 中 draft-ietf-hpke-hpke-06 附录 D 的边界情形和 P-384 的参数集，以及 `crypto/evp/test/` 中被拒绝的被封装密钥 |

来源的许可条款：所引文档（各自的条款）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；Botan（BSD-2-Clause）；BoringSSL（Apache-2.0）；CFRG 的 test-vectors.json（IETF Trust，BCP 78）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
