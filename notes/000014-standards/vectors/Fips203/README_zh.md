# FIPS 203 的向量

| 文件 | 来源 |
|---|---|
| `acvp/` | NIST 的 ACVP-Server 中 ML-KEM 的三个文件夹的 `internalProjection.json`，commit c719d09ba78c |
| `wycheproof/` | Wycheproof，testvectors_v1，commit 3fa63dd0344a |
| `cctv/` | C2SP 的 CCTV 中 ML-KEM 的 `intermediate`、`modulus`、`strcmp` 和 `unluckysample` 文件夹，commit b88c4b206254 |
| `kat/` | Python 包 cryptography_vectors 50.0.2 的每个 ML-KEM 文件中 1000 个已知答案的前 5 个 |
| `checks.vec` | 格式 `acvp-mlkem-first` 和 `acvp-mlkem-parts` 中 ML-KEM-512 的行，它们把每个检查从两个方向各做一次 |
| `text.vec` | 标准中的值 |

格式 `acvp-mlkem-parts` 从 ACVP 的密钥导出 K-PKE、一个失败的生成器和密钥对检查的用例。CCTV 的文件遵循标准的草案，即仅从 d 导出 ρ 和 σ。在两个文本一致的范围内，从 ρ 和 σ 起使用它们。`tools/random/Fips203.py` 依据文本中的数学计算内部函数。

来源的许可条款：所引用的文档（各自的条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../LICENSE.wycheproof)）；cryptography_vectors（Apache-2.0 OR BSD-3-Clause）；CCTV ML-KEM（CC0-1.0）。
