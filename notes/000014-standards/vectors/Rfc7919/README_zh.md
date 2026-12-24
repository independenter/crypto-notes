# RFC 7919 的向量

`text.vec` 有文本中的数字以及紧挨其边界的值。各个群由 `tools/random/Rfc7919.py` 与 OpenSSL 的群比较。`outside/lowest.py`（需要 gmpy2）检验附录 A 的每个 X 是否为给出安全素数的最低者。它对全部五个群、以及 RFC 3526 的六个群都得到肯定结论。

来源的许可条款：所引文档（各自的条款）。
