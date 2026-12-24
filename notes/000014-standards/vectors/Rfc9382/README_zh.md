# RFC 9382 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 第 6 节、附录 B，以及 3.3、5 和 7 中条件的两侧 |
| `rfc9383.vec` | 同样的点，按 RFC 9383 的打印形式 |
| `../Rfc9383/matter.json` | P-256 上和不在其上的点，以及确认密钥，RFC 9383 的 draft 01 按与本 RFC 相同的方式派生它们 |
| `krb5.json` | [krb5](https://github.com/krb5/krb5) 在 commit 7a4722da9307 中 SPAKE 预认证（RFC 9588）测试的值：edwards25519、P-256、P-384 和 P-521 上的份额和 K |

附录 B 覆盖表 1 的一行。对其余各行中的剩余步骤，随机向量从外部实现取得群、KDF 和 MAC，但不取协议的步骤。

来源的许可条款：所引文档（各自的条款）；krb5（BSD-2-Clause）。
