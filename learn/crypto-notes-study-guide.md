# 学习笔记：Anthropic crypto-notes 项目拆解与学习路径

来源：https://github.com/anthropics/crypto-notes
学习 fork：git@github.com:independenter/crypto-notes.git（本地 `origin`；源仓库为 `upstream`）
整理日期：2026-12-23
标签：密码学、后量子、PQC、形式化验证、Lean、Rust、国密

## 一、项目定位

2026 年 12 月 22 日公开，包含 222 篇编号研究笔记，其中多篇署名 By Claude
采用 MIT / CC0 双许可，不接受 PR 与 Issue
官方定性：未打磨的研究草稿与工作构想，非正式协议提案，未经同行评审
主题横跨后量子密码工程、区块链抗量子迁移、计算复杂性与量子查询复杂度

## 二、知识分支（五个）

项目定位：笔记体量与性质、许可协议、阅读边界
后量子密码工程：ML-DSA 门限签名（000001）、P-521/P-384 常时间底层库（000002）、FrodoKEM 优化（000004）、ML-KEM、Rust 实现与测试向量、机器码级证明
区块链抗量子迁移：000011 比特币（P-521 + SHA-256 SHRINCS 备份、17 章、签名约 5777 字节、每区块交易约 4700→300 余笔）、000012 与 Zcash（Tachyon、12 种实验账本设计）
理论与数学：Kolmogorov 电路下界（000139）、Aaronson–Ambainis（000140）、四维球面识别（000142）、LWE/格假设、哈希、组合数学
使用边界：草稿性质、实验代码不可用于生产、与个人账号口令无关

## 三、三个学习入口

### A. 首选入口：notes/000014-standards

把 88 份标准（31 份 NIST、55 份 RFC、SEC 1、X.690 相关）逐条转写成可执行 Lean 定义，保留原文顺序、命名和步骤编号；每份文档都配一张 clause table，标出定义与原文的偏离；另附文档间横向比较、测试向量，以及已证明等价的加速版本。这一入口主要用于补齐“概念懂、计算模糊”的缺口。

注意：不包含 GM/T 国密标准，需要自己映射。

### B. 动手入口：notes/000016-fast-hash-to-group-p384-p521

DERIVE 仅 5 行、3 个常数，一次开方加一个 Legendre 符号，无点加；输出与均匀分布的统计距离 P-384 为 2⁻¹⁹⁵、P-521 为 2⁻²⁶³。其 Lean 开发建在 000014 之上，读完自然回到入口 A。

### C. 阅读样板：notes/000001-threshold-ml-dsa

在不改验证端（FIPS 204 / ML-DSA-65）的前提下实现多方协同签名；35 个完整设计，各有规格、证明、Rust 与基准；check.sh quick|one|full|mutants|timing 五档验证。仓库多数笔记沿用同一目录约定，学会一篇即掌握 222 篇的打开方式。

## 四、四层读法（可复用）

README 三段：解决的问题、做法、代价
tour / writeup / spec：数学对象与参数，只求能复述输入输出与成本
code：跑起来，改一个常数看向量变化
lean / proofs：看它声称与假设了什么。注意“定义符合条文”本身不可证，只能靠测试向量、外部实现比对、变异测试支撑

## 五、按国密背景展开

| 已掌握 | 仓库展开点 |
|---|---|
| SM2（椭圆曲线签名、加密、密钥交换） | 000016 → 000002（域运算与常时间求逆）→ 000011（迁移取舍） |
| SM3（哈希） | 000100（短碰撞界）、000101（量子建议下碰撞界）、000108 |
| SM4（分组密码 / Feistel 结构） | 000104（六轮 Feistel）、000105（Luby–Rackoff 界）、000109（量子 Feistel） |
| SM2 门限签名 | 000001 |
| 从假设到方案 | 000024、000025、000059（KEM 构造） |
| 协议原语 | 000013（VRF） |

缺口记录：SM9 这类标识密码与双线性配对在该仓库中没有对应条目，这是项目重心所致，并非遗漏。

## 六、风险与待办

全部内容未经同行评审，附带代码未实现恒定时间、不主动清理密钥，不可用于生产
已完成：000014 的 24 小时逐日清单见 [TODO.md](000014-standards/TODO.md)；SM2/SM3/SM4 与对应国际标准的条款对照见下方第七节与各工作区 `GmtNNNN/clauses.tsv`。
待办：SM9 工作区（等 Python 参考实现与 KAT 验收，见 [HANDOVER-2026-12-24.md](HANDOVER-2026-12-24.md) §6）。

## 七、国密工作区 ↔ 000014 原件对照表（2026-12-24）

三个已验证工作区全部按 000014 的「主定义 + 引理 + Fast 孪生 + Kernel 向量 + clauses.tsv + Main」六件结构组织；下表是每条主线产出对应的上游原件与关键差异，也是「一条自己的映射笔记」的汇总（各工作区 `GmtNNNN/clauses.tsv` 则逐条款给出 `clause / kind / leanNames / departure`）。

### 7.1 SM4 ↔ FIPS 197（AES）

| 我们的文件 | 000014 原件 | 映射与差异 |
|---|---|---|
| `gmt0002-sm4/Gmt0002.lean` | [Fips197.lean](../notes/000014-standards/lean/Standards/Fips197.lean) | 字 `BitVec 32` + `Vector` 取表仿 Fips197；AES 是 SPN（SubBytes/ShiftRows/MixColumns/AddRoundKey），SM4 是 32 轮非平衡 Feistel 变体，`F = T(X₁⊕X₂⊕X₃⊕X₄⊕rkᵢ)`，同用 S 盒但线性层 L 为 2/10/18/24 位循环左移 |
| `gmt0002-sm4/Gmt0002/Lemmas.lean` | [Fips197/Lemmas.lean](../notes/000014-standards/lean/Standards/Fips197/Lemmas.lean) | `forall_byte` + `decide +kernel` 的表驱动证明模式；`linL_xor` 用 `bv_decide` 证线性层 |
| `gmt0002-sm4/Gmt0002/Fast.lean` | [Fips197/Fast.lean](../notes/000014-standards/lean/Standards/Fips197/Fast.lean) | 4 张 256 项 T 表（`Tf0..Tf3`，旋转量 24/16/8）替代逐字节 S 盒 + L；`@[csimp] theorem T_eq / T'_eq` 接回主定义 |
| `gmt0002-sm4/Gmt0002/Kernel.lean` | [Fips197/Kernel.lean](../notes/000014-standards/lean/Standards/Fips197/Kernel.lean) | 附录 A.1 的 32 个轮密钥、密文、解密回代、CK 公式、字节接口六条 `decide +kernel` 定理 |
| `gmt0002-sm4/Gmt0002/clauses.tsv` | [Fips197/clauses.tsv](../notes/000014-standards/lean/Standards/Fips197/clauses.tsv) | 记录 3 处 departure（S 盒两处 OCR、§7.1 反序变换笔误、§7.3 CK `mod 356` 应为 256） |

### 7.2 SM3 ↔ FIPS 180-4（SHA-256）

| 我们的文件 | 000014 原件 | 映射与差异 |
|---|---|---|
| `gmt0004-sm3/Gmt0004.lean` | [Fips180.lean](../notes/000014-standards/lean/Standards/Fips180.lean) | 填充 → 16 字解析 → push 型 `schedule` → 64 轮 `foldl` → 迭代压缩，逐层仿 SHA-256；差异：SM3 消息扩展用 P1 与异或（SHA-256 用 σ0/σ1 与加），轮常量两段 79cc4519 / 7a879d8a，末轮反馈是 `V ⊕ ABCDEFGH` 而非 SHA-256 的模 2³² 加 |
| `gmt0004-sm3/Gmt0004/Lemmas.lean` | [Fips180/Lemmas.lean](../notes/000014-standards/lean/Standards/Fips180/Lemmas.lean) | `getElem_schedule_of_lt` / `getElem_schedule` 直接照抄 push 型递推证明；`pad_length` 用 `Standards.mod` 证明 64 整除（修旧版 Nat 截断 bug）；`rotl_xor` / `P0_xor` / `P1_xor` 逐位证明 |
| `gmt0004-sm3/Gmt0004/Fast.lean` | [Fips180/Fast.lean](../notes/000014-standards/lean/Standards/Fips180/Fast.lean) | UInt32 版 `schedule` / `rounds` / `CF` / `compress`，`map_schedule` + `rounds_eq` 折叠回主定义，`@[csimp] CF_eq / compress_eq`；与 SHA-256 Fast 同一模板 |
| `gmt0004-sm3/Gmt0004/Kernel.lean` | [Fips180/Kernel.lean](../notes/000014-standards/lean/Standards/Fips180/Kernel.lean) | 附录 A.1 "abc"、送检材料附录2 自检、A.2 "abcd"×16 双块三条 `decide +kernel` 定理 |
| `gmt0004-sm3/Gmt0004/clauses.tsv` | [Fips180/clauses.tsv](../notes/000014-standards/lean/Standards/Fips180/clauses.tsv) | 记录源 md 页断点丢公式、A.1.5 两处 OCR、A.1.4 逐轮错格，以及旧版 `pad`/`CF` 两处 bug |

### 7.3 SM2 ↔ Field / Curve / FIPS 186 / RFC 5869

| 我们的文件 | 000014 原件 | 映射与差异 |
|---|---|---|
| `gmt0003-sm2/Gmt0003.lean` | [Field.lean](../notes/000014-standards/lean/Standards/Field.lean)、[Curve.lean](../notes/000014-standards/lean/Standards/Curve.lean) | 直接实例化正库 `GF p`（模逆 `x^(p-2)`）与 `Weierstrass`（y²=x³+ax+b），点乘走 `iterate` 平方-乘；即「用正库已证明的定理加速子过程」 |
| `gmt0003-sm2/Gmt0003.lean`：`kdf` | RFC 5869 HKDF 一族（[Rfc5869.lean](../notes/000014-standards/lean/Standards/Rfc5869.lean)） | SM2 的 KDF 是 `SM3(Z ∥ ct32)` 计数器拼接，结构与 HKDF-Expand 的计数器思想相近，但无 salt/extract 阶段、杂凑固定 SM3 |
| `gmt0003-sm2/Gmt0003.lean`：`verify` | [Fips186.lean](../notes/000014-standards/lean/Standards/Fips186.lean) 的 ECDSA `verify` | 同样是 `t = (r+s) mod n` 后组合 `[s]G + [t]Q` 并比对 `e + x₁'`；差异：SM2 的 `e = SM3(Z_A ∥ M)` 含用户标识 `Z_A`，而 ECDSA 直接截断消息杂凑；SM2 另要求 `r,s ∈ [1,n-1]` 且 `t ≠ 0` |
| `gmt0003-sm2/Gmt0003/Kernel/` | [Fips186/clauses.tsv](../notes/000014-standards/lean/Standards/Fips186/clauses.tsv)（正库未附 Fips186/Kernel.lean，向量依据走 `vectors/Fips186/`） | 按证据源拆 9 个子文件；KatVectors 标准曲线三条 + 0003.2 附录 A 测试曲线 `Z_A → e′ → [s]G / [t]P_A / [k]G → verify` 子步骤锚点 |
| `gmt0003-sm2/Gmt0003/clauses.tsv` | [Fips186/clauses.tsv](../notes/000014-standards/lean/Standards/Fips186/clauses.tsv) | 记录 md 参数区 5 处 OCR 错（以曲线方程 + `n·G=O` + 双 KAT 锁定）与旧版 4 处代码 bug |

**与 000014 正库的一处诚实偏离**：SM2 的 256 位点乘在 `decide +kernel` 下证明项超 20 GB（本机 OOM），故点乘锚点用 `native_decide`（原生归约、内核可检、无 `sorry`），其余轻量断言仍用 `decide +kernel`；详见 `gmt0003-sm2/Gmt0003/Kernel.lean` 与当日日志。
