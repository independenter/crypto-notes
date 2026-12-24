# FIPS 205 第二文本的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | 从 NIST 的 ACVP-Server，`gen-val/json-files`（commit c719d09ba78c）中同名文件夹里选取的测试 |
| `../Fips205/boringssl/`、`../Fips205/botan/` | 与第一文本相同之处 |
| `text.vec` | 表 2 及正文中的数值 |

名称以 `-24` 结尾的集合不在 FIPS 205 之中。它们的签名可被验证，因为其 `lg_w` 为 2 和 3，且只有一层。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）。
