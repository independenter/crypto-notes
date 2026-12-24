# RFC 4493 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | RFC 中的示例，以及其中第一个的更短 MAC |
| `sample/`, `../Sp80038b/` | SP 800-38B 向量中用 AES-128 的用例 |
| `cavp/` | NIST 的 CMAC 以 AES-128 做验证的 CAVP 向量，由 commit 32e349419193 的 BoringSSL 再分发 |
| `botan/` | Botan 的 CMAC 向量，其中用 AES-128 的那些被运行，来自 commit a473354ff73b 的 `src/tests/data` |
| `libtomcrypt/` | commit dec63c00207d 的 LibTomCrypt 的 `notes/omac_tv.txt` 中关于 AES 的部分：直到两块的每个长度 |
| `rooterberg/` | Rooterberg 的 MAC 为 128 和 96 比特的 AES-CMAC 向量，commit d446fbab802c，未在此采样 |

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；Botan（BSD-2-Clause）；CAVP（NIST）；BoringSSL（Apache-2.0）；LibTomCrypt（Unlicense）。
