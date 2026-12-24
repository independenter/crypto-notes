# FIPS 186-5 第二文本的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 各表、B.5 的示例以及每个域的末端，由 `tools/fips186-second.py` 生成 |
| `acvp/` | NIST 的 ACVP-Server，commit c719d09ba78c。对于 ECDSA 密钥与签名生成，取每组中的第一个测试 |
| `wycheproof/` | Wycheproof，commit 3fa63dd0344a |
| `../Fips186/`、`../Sp800186/` | 来自 CCTV、BoringSSL 和 Botan 的素数、逆元与平方的候选值 |

服务器对 4096 位的模数取强度 128。已发布的向量中没有达到候选值数量上限、种子回绕或对 `q` 的第二次尝试的情形。随机向量在小参数上则做到了。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）；Botan（BSD-2-Clause）；BoringSSL（Apache-2.0）；CCTV keygen（0BSD OR CC0-1.0）。
