# 向量

每个文件夹存放一份文档或共享部件的向量；其中的 README 记录每个文件的来源，以及哪些用例经过改编或被省略。`sources.tsv` 把文件划分到 `short`、`long` 和 `fast` 三个集合，并为每个文件指定读取它的[转换器](../tools/convert/)。以 `.vec` 结尾的文件使用[运行器的格式](../lean/Run/Value.lean)。以语言或库命名的子文件夹存放生成此类文件的程序。

不保存大文件，某些来源的文件也不保存。`complete.sha256` 列出它们；除文件夹 README 另有说明外，`sample/` 中有从它们抽取的样本行。在笔记所在目录中运行 `python3 tools/fetch-vectors.py DIR` 可从公开来源抓取它们，程序文本与捕获值中的提取由 `tools/extract.py` 完成，而 `VECTORS=DIR ./check.sh one DOC` 运行某份文档（如 `Fips203`）的向量。公开来源包括 NIST 的 [ACVP-Server](https://github.com/usnistgov/ACVP-Server)、MLS 工作组的 [mls-implementations](https://github.com/mlswg/mls-implementations)、C2SP 的 [Wycheproof](https://github.com/C2SP/wycheproof) 与 [CCTV](https://github.com/C2SP/CCTV)、[BoringSSL](https://github.com/google/boringssl) 的测试数据、程序所列其他库的数据，以及 Python 包 [cryptography_vectors](https://pypi.org/project/cryptography-vectors/)。
