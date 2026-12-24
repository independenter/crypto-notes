# RFC 7664 的向量

| 文件 | 来源 |
|---|---|
| `text.vec` | 第 3.2、3.3、3.4 和 4 节 |
| `rfc8492.vec` | RFC 8492 附录 A 中的 commit 和预主密钥，该附录在 TLS 中于 brainpoolP256r1 上运行这个交换 |
| `erratum5727.vec` | RFC 8492 的 erratum 5727（已报告）中的同样内容，连同种子和被约减到它的那个值 |
| `hostap.json` | [hostap](https://github.com/zephyrproject-rtos/hostap) 在 commit 84a4c843792f 中 SAE 和 EAP-pwd 测试的值，它们是这个交换在 IEEE 802.11 和 RFC 5931 中的形式：P-256 上的一次交换，以及 P-256 上和两个模素数的群中、被接受或拒绝的全长 commit。转换器按下文找到口令元素，并把秘密与文件中的密钥核对。图 1 的循环用 SAE 的函数给出同一个元素，其种子不被约减。 |

RFC 8492 打印为 PE.x 的值不是曲线上某个点的 x 坐标，这正是该 erratum 所报告的。在来自 RFC 8492 的两个文件中，口令元素由服务器的掩码和元素计算。客户端的元素和秘密与它一致，erratum 的 PE.x 也是如此。

RFC 7664 没有向量，也不固定任何哈希函数、KDF 或编码。随机向量来自文本在 Python 中的第二次呈现。

来源的许可条款：所引文档（各自的条款）；hostap（BSD-3-Clause）。
