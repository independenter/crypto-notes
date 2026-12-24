# RFC 6979 第二文本的向量

| 文件 | 来源 |
|---|---|
| `rfc-*.vec` | A.2 的 170 个签名，以及其中 43 个为 3.3 重复使用的 k 值，由 `tools/rfc6979-second.py` 生成，曲线参数取自 OpenSSL 3.0.13 |
| `text.vec` | A.1 的数值，以及每条拒绝情形 |
| `acvp.vec` | commit c719d09ba78c 的 NIST ACVP 向量：DetECDSA-SigGen 从第 34 个起每隔 44 个取一个 |
| `../Rfc6979/cctv/` | 其中的那个签名 |

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）。
