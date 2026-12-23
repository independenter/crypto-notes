# 000014 学习 TODO · 24 小时计划（Lean 初学者版）

起点：2026-12-23，已完成约 1 小时（建好 `lakefile.toml` / `Main.lean`，跑通 `#eval`，弄清 `import` / `open`、`#eval`、`Correct` 与 `Fips202/` 文件夹），随后**当天停止学习**。实测节奏比原计划慢，且**尚不懂 Lean 语言**，因此本计划按「先读懂、再动手；一次只啃一个小定义」重排，共 **24 小时**，从下次开始执行。

**节奏原则**

1. 第一轮严格照 `SOUNDNESS.md` 的 Reading guide：**跳过证明、`Fast` 孪生、`Lemmas`**，只看定义、条款表、步骤号注释和向量。
2. 先看中文译本 `*_zh.md` 建立框架，再回英文原件核对术语与链接。
3. 每个阶段产出一段自己的「国密 ↔ 标准」对照笔记，写进学习日志；不追求读完 88 份文档。
4. 卡在 Lean 语法时，先查 `lean/Standards/Basic.lean` 与本目录 `Main.lean` 的注释，或在 `Main.lean` 里写最小 `#check` / `#eval` 试验，不要陷进证明细节。
5. 不跑 `./check.sh full`（本机内存不足）；需要验证时只跑 `lake env lean Main.lean` 或 `./check.sh quick <DOC>`。

## 24 小时总览

| 时段 | 小时 | 阶段 | 主题 |
|---|---:|---|---|
| H01–H02 | 2 | 当前文档 | 下次继续：入门框架与记号（**当前文档留 2 小时**，2026-12-23 顺延） |
| H03–H05 | 3 | Lean 最小语法 | 类型、`def`、`#check`、`#eval`、`Vector`/`Fin`、`bound` |
| H06–H07 | 2 | 阅读方法 | 条款表、证据分级、向量怎么读 |
| H08–H11 | 4 | **SM3 ↔ FIPS 180-4** | 摘要：填充、压缩、比特序、长度前置条件 |
| H12–H16 | 5 | **SM2 ↔ 曲线与 ECDSA** | 曲线参数、群律、ECDSA、确定性 $k$ |
| H17–H19 | 3 | **SM4 ↔ AES 与模式** | 分组密码与 ECB/CBC，结构差异 |
| H20–H21 | 2 | 配套原语 | HKDF、DER、PKCS #1 |
| H22–H23 | 2 | 后量子初探 | FIPS 203 SampleNTT 逐行读 |
| H24 | 1 | 复盘 | 24 小时总结与下一阶段安排 |

合计：2 + 3 + 2 + 4 + 5 + 3 + 2 + 2 + 1 = **24 小时**。

---

## H01–H02（2 h）当前文档：入门框架与记号 —— 下次继续（2026-12-23 顺延）

> 2026-12-23 已结束当日学习，这 2 小时**全部留给当前文档/入门阶段**，顺延到下次，不提前进入 SM3/SM2。

- [ ] H01（60 min）慢读 `../../notes/000014-standards/README_zh.md` 的「阅读一个定义」全节：长度（`Vector` vs `List`）、前提与拒绝、循环（`IfEnds` / `partial_fixpoint`）、条款表 5 种 kind、含糊条款。
- [ ] H01（续）读 `../../notes/000014-standards/SOUNDNESS_zh.md` 的「阅读指南」与「局限」，确认第一轮可以跳过哪些文件。
- [ ] H02（60 min）只查 `../../notes/000014-standards/lean/Standards/Basic.lean` 中 6 个记号：`Bits`、`Byte`、`Bytes`、`Vector`、`bound`、`IfEnds`；把定义抄进 `Main.lean` 注释或自己的速查表。
- [ ] H02 在 `Main.lean` 试 2 条最小命令：`#check bitsOfBytesLsb`、`#eval SHA3_256 []`（可对照 `Fips202/Kernel.lean` 的空串向量）。
- [ ] 收尾：在新日志写下 3 个待解疑问。

产出：能用自己的话复述 clause table 的 `defined / proved / guidance / elsewhere / omitted` 与 A/B/C/D 分级。

## H03–H05（3 h）Lean 最小语法与动手练习

- [ ] H03 `import` / `open` / 命名空间 / 全名，对照 `Main.lean` 的注释重读一遍；试 `#check Standards.Fips202.SHA3_256` 与 `#check Fips202.SHA3_256`。
- [ ] H03 `def`、函数类型 `A → B`、`∀ M, ...` 与 `Prop` 的区别；理解 `Correct` 为什么是命题而不是程序。
- [ ] H04 `List` 与 `Vector n` 的差别；`Fin n` 的下标与范围证明是什么；`bound` 怎样自动补证明（只看 `Basic.lean` 中 1–2 个用例）。
- [ ] H04 在 `Main.lean` 写 2 个极小 `def` 并 `#eval`（例如字节反转、两字节拼接），体会「类型先于实现」。
- [ ] H05 `partial_fixpoint` 与 `IfEnds` 的语义：`none` = 不终止、`some none` = 拒绝；回看 `README_zh.md` 的 FIPS 203 例子，只用眼睛读、不追求写循环。
- [ ] H05 小结一张「Lean 最小语法速查表」贴在 `2026-12-23.md` 或 TODO 末尾。

产出：看到一条简单 Lean 定义，能分清「输入类型 / 输出类型 / 前置证明 / 计算步骤」。

## H06–H07（2 h）阅读方法与向量

- [ ] H06 打开 `../../notes/000014-standards/DOCUMENTS_zh.md`，查 `Fips180`、`Fips202` 的 A/B/C/D 等级与「Texts and gaps」里没有外部向量覆盖的部分。
- [ ] H06 对照 `../../notes/000014-standards/lean/Standards/Fips202/clauses.tsv` 的 `6.1` 行与 `Fips202.lean:232`，体会 `clause / kind / leanNames / departure` 四列怎么用。
- [ ] H07 读 `../../notes/000014-standards/vectors/README_zh.md` 与 `vectors/Fips202/README.md`，再看 `vectors/Fips202/text.vec` 的 1 行：输入怎么编码、期望输出在哪。
- [ ] H07 读 `../../notes/000014-standards/lean/Run/Value.lean` 的开头，知道 `.vec` 的一行如何对应一次函数调用（不追实现细节）。

产出：能独立按官方 5 步（见 `2026-12-23.md`）打开一份文档。

## H08–H11（4 h）SM3 ↔ FIPS 180-4（摘要）

- [ ] H08 读 `../../notes/000014-standards/lean/Standards/Fips180/clauses.tsv`（只看 clause / kind / departure 三列）与 `DOCUMENTS_zh.md` 中 FIPS 180-4 的缺口（SHA-512/t 除 224/256 外无外部向量）。
- [ ] H09 对照 SM3 与 `Fips180.lean` 的**比特/字节序**与**填充**：消息如何分组、长度字段多少位、填充如何表述（MSB vs LSB）。
- [ ] H10 对照压缩函数：消息字扩展、轮函数、常量来源；记下 SM3 与 SHA-256 的主要结构差异，不读 Lean 证明。
- [ ] H11 看 `vectors/Fips180/text.vec` 的一条具体向量，并在 `Main.lean` 或 `lake env lean` 里试一次 `#eval`（用 `Fast` 孪生即可）；写「SM3 vs SHA-256」对照笔记。

产出：一份「SM3 vs SHA-256」对照（填充、压缩、比特序、长度前置条件各一段）。

## H12–H16（5 h）SM2 ↔ 曲线与 ECDSA

- [ ] H12 先读共享模块的类型与参数：`Basic.lean` 的 `mod`、以及 `Field.lean` / `Curve.lean` / `Domain.lean` 的开头与记号（不读证明）。
- [ ] H13 读 `Sp800186/clauses.tsv`，对照 `Sp800186.lean` 开头：素域 Weierstrass 曲线参数、点的表示、群律、`[n]X` 与余因子。
- [ ] H14 读 `Sec1/clauses.tsv` 与 `Sec1.lean` 中 ECDSA/点编码相关条款：签名、验算、公钥检查；与 SM2 签名步骤对照。
- [ ] H15 读 `Fips186/clauses.tsv` 中 ECDSA 条目与 `Fips186.lean` 的 `HashFunction` 定义；记下 FIPS 186-5 与 SEC 1 在输入上的差异。
- [ ] H16 读 `Rfc6979/clauses.tsv` 的确定性 $k$ 生成，与 SM2 的 $k$ 生成做对照；写「SM2 ↔ 标准」映射笔记。

产出：SM2 曲线/签名步骤与 SP 800-186 / SEC 1 / FIPS 186-5 / RFC 6979 的对应与差异表。

## H17–H19（3 h）SM4 ↔ AES 与工作模式

- [ ] H17 读 `Fips197/clauses.tsv`、`Fips197.lean` 的状态与轮结构；对照 SM4 的 Feistel 与 AES 的 SPN，记下结构差异（SM4 自身另见本仓库 `000104` / `000105`）。
- [ ] H18 读 `Sp80038a/clauses.tsv` 与 `Sp80038a.lean`：ECB、CBC、CTR 的条款与长度前提；与 SM4 常见工作模式对照。
- [ ] H19 看 `vectors/Fips197/text.vec` 或 `vectors/Sp80038a/` 一条向量，确认「输入怎么编码、期望输出是什么」；写对照笔记。

产出：一张「SM4 与 AES/SM4 模式」的条款映射与差异清单。

## H20–H21（2 h）配套原语

- [ ] H20 `Rfc5869/clauses.tsv` + `Rfc5869.lean`（HKDF：Extract / Expand、长度前提），对照国密 KDF。
- [ ] H21 `X690/clauses.tsv` + `X690.lean`（DER）与 `Rfc8017/clauses.tsv` + `Rfc8017.lean`（PKCS #1）：ASN.1 编码与填充；各 30 min，只抓结构与条款表。

产出：两条「工程里最容易踩坑」的编码/长度约束记录。

## H22–H23（2 h）后量子初探

- [ ] H22 重读 `README_zh.md` 的 FIPS 203 Algorithm 7 例子，再逐行读 `lean/Standards/Fips203.lean` 的 `SampleNTT` 与其 `clauses.tsv` 两行（只用眼睛读）。
- [ ] H23 看 `vectors/Fips203/README.md` 与 `Kernel.sampleNTT` 的陈述，理解 `SampleNTT_eq_some` 在说什么；不碰 NTT 环同构证明。

产出：用自己的话解释「为什么循环用 `partial_fixpoint` + `IfEnds`」。

## H24（1 h）复盘与下一阶段

- [ ] 核对本 TODO 的勾选与实际用时，把未完成的项顺延或删减，不硬凑进度。
- [ ] 在 `2026-12-23.md`（或新日志）补进 3 个待解疑问与下一个 24 小时的目标。
- [ ] 决定：继续深入国密映射，还是先补 Lean 语法（`#check` / `rw` / `simp` / 简单 `theorem`）。

---

## 进度记录

| 时段 | 计划小时 | 实际用时 | 完成日期 | 备注 |
|---|---:|---:|---|---|
| H01–H02 当前文档 | 2 | 0（顺延） | | 2026-12-23 完成约 1 h 建工程与答疑后停止当日学习；H01–H02 的 2 h 全部顺延到下次 |
| H03–H05 Lean 最小语法 | 3 | | | |
| H06–H07 阅读方法 | 2 | | | |
| H08–H11 SM3 ↔ FIPS 180-4 | 4 | | | |
| H12–H16 SM2 ↔ 曲线与 ECDSA | 5 | | | |
| H17–H19 SM4 ↔ AES 与模式 | 3 | | | |
| H20–H21 配套原语 | 2 | | | |
| H22–H23 后量子初探 | 2 | | | |
| H24 复盘 | 1 | | | |

## 待解疑问（下次复盘时填）

1.
2.
3.
