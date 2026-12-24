# SP 800-56C 第二文本的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 正文中的各表、常数与示例 |
| `acvp.vec` | NIST 的 KDA-OneStep、KDA-OneStepNoCounter、KDA-TwoStep 与 KDA-HKDF（ACVP-Server，commit c719d09ba78c）中均匀间隔的短行 |
| `wycheproof.vec` | Wycheproof 关于 HKDF 的向量中均匀间隔的短行，位于 commit 3fa63dd0344a |

完整文件从各第一文本的目录读取。HKDF 的向量按两步方法运行，无计数器的那些仅按辅助函数运行。此处没有任何外部来源提供不以整字节结束的输入。

来源的许可条款：所引文件（各自条款）；ACVP-Server（NIST）；Wycheproof（[Apache-2.0](../../../vectors/LICENSE.wycheproof)）。
