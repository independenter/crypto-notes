# SP 800-56A 第二文本的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 表 1 与表 24 至 26、截断的示例，以及密钥、nonce 与确认出现的位置，依据正文写出 |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c |
| `cavp/` | NIST 的 CAVP 文件与 RFC 5114 的示例，来自 cryptography_vectors 50.0.2 |
| `wycheproof/` | Wycheproof，commit 3fa63dd0344a |

NIST 的向量覆盖全部七种 ECC 方案与四种 FFC 方案（dhHybrid1、dhEphem、MQV1、dhStatic）。其余三种方案、各原语的拒绝情形、从给定位串进行的密钥生成以及 FixedInfo 的格式，则只有随机向量。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；CAVP（NIST）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）。
