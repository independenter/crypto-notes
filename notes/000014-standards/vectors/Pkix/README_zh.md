# PKIX 各结构的向量

| 文件 | 来源 |
|---|---|
| `limits.vec` | 界限与拒绝，依据文本写出 |
| `outside/` | 在 RFC 8410、RFC 9881、RFC 9909 和 RFC 9935 的文件夹中生成 Bouncy Castle 向量的程序 |
| `hackathon/` | IETF Hackathon 的 pqc-certificates 中二十个提供者的 `artifacts_certs_r5.zip`，commit 950431193399，各以其提供者命名 |
| `pkits/` | NIST 的 PKITS 中带 ML-DSA-44 和 SLH-DSA-SHA2-128s 的证书和吊销列表，来自同一仓库 |
| `pkilint/`, `zlint/` | 来自 pkilint（commit 1e057c22e31e）和 ZLint（commit 8ee844c396d3）测试的证书，及其对密钥用途和密钥编码的判定 |
| `boringssl/` | BoringSSL 的 `crypto/evp/test`，commit 32e349419193 |

对 Hackathon 的文件，每个证书用其签发者的密钥验证并检查其密钥用途，每个私钥与证书比对并解封装密文。签发者在文件中没有密钥的签名被排除，`tools/convert/Pkix.py` 列出的文件和扩展也是如此。
