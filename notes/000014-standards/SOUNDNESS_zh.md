# 可靠性

本库的主张分两类。第一类：[lean/Standards](lean/Standards/) 中的每个定义，除条款表所列出入外，都表达了对应条款的含义。这是对「解读」的主张，因此靠检验和论证，而非证明。第二类主张是关于定义的定理，即文档对它们所断言的内容，以及它们与其他表述的相等性。Lean 的内核从三个标准公理出发接受这些定理。[con-leche 与 nanoda](../../tools/lean/README.md#other-kernels) 是内核的另外两种实现，它们接受条款表所指名的定理，但 con-leche 有三个例外（[T3](#trusted-base)）。没有证明使用 `sorry`、`native_decide` 或我们自添的公理，也没有定义带有 fuel（替代终止性的步数上限）。

主要风险是没有外部来源能够触及的误解。在[证据 A 档](DOCUMENTS.md#evidence)的文档中，在等价性证明覆盖的输入上，这种风险最小；在错误路径、长度边界、字节内部结束的字符串，以及 C、D 档文档中，风险最大。最可能残留的缺陷，是条款散文中被 Lean 遗漏、且没有专门行说明的条件与情形，[估计有 80 至 170 处](#testing-the-tests)。所读文本副本和勘误表中的缺口是另一类风险（T1）。

## 主张

| 用词 | 含义 |
|---|---|
| 已证明（proved） | 有一条具名定理，Lean 内核可从 `propext`、`Classical.choice` 和 `Quot.sound` 接受 |
| 已测试（tested） | 在一些输入上运行过 |
| 已论证（argued） | 在表格的某一行中以文字说明 |
| 信任（trusted） | 一旦有错就会使某项主张失效的文本、工具或程序（T1 至 T6，[见下](#trusted-base)） |

`DOC` 表示一份文档，如 `Fips203`，`DOC/` 表示它在 `lean/Standards` 中的文件夹。关于 `DOC.lean` 的陈述同样适用于 `DOC/Requirements.lean`。*孪生函数*（twin）是编译代码为替代定义而调用的更快函数；*第二文本*（second text）是同一文档的另一种转写；*变异体*（mutant）是只改动一处的定义。在 `DOC/` 中，`Lemmas` 存放证明，`Kernel` 存放内核中的求值，`Fast` 存放孪生函数。

| 主张 | 状态 | 位置 | 依赖于 |
|---|---|---|---|
| 大纲中的每一条（编号条款与步骤的列表）都有一行；算法的每一步都有注释；`DOC.lean` 中的每个定义和 `theorems/` 下的每个定理都在某一行中 | 由 [clauses.py](tools/clauses.py) 测试 | `DOC/outline.tsv`、`DOC/clauses.tsv` | T1、T2 |
| 一个定义表达了其条款的含义 | 已论证，并由以下各项检验 | `DOC.lean` | T1 |
| 截断减法、除法、默认值与列表截取（`take`、`drop`）无害 | 已论证，写在 [Audit.lean](tools/Audit.lean) 发现此类情形时所要求的行中 | `DOC/clauses.tsv` | |
| *proved* 类行中的陈述 | 已证明 | `DOC/Lemmas`、`DOC/Kernel`、[theorems](theorems/Theorems/) | T3 |
| 域是 Mathlib 的域；群律是其 Weierstrass 曲线的群律，Montgomery 与完备 Edwards 曲线通过同构得到 | 已证明 | [Field](theorems/Theorems/Field.lean)、[BinaryField](theorems/Theorems/BinaryField.lean)、[Curve](theorems/Theorems/Curve/)、[Domain](theorems/Theorems/Domain.lean) | T3 |
| 每个孪生函数等于其定义 | 已证明 | `DOC/Fast` | T3 |
| 定义给出向量的预期结果 | 已测试 | [vectors](vectors/) | T4、T5 |
| 与 verified-garbage、SymCrypt、wychelean 在指明输入上的相等性 | 已证明 | [references](references/) | T3、T6 |
| 与 Cryptol 和 F\* 规格在[所列操作](references/README.md#specifications-in-other-languages)上的一致性 | 已测试 | [references/run](references/run/) | T5、T6 |
| 与第二文本在两者共同接受的输入上的相等性 | 已证明 | [second](second/) | T3 |
| 每个变异体都被抓住或得到解释 | 已测试，其余已论证 | `DOC/survivors.tsv` | T3 至 T5 |

`DOC/claims.lock` 中的哈希固定了表格所指名的定义与定理陈述，因此任一方发生变化都能被看出。

## 证据的种类

| 种类 | 做法 | 价值 |
|---|---|---|
| 已发布向量 | 文档中的例子、NIST 的验证集（ACVP 与较早的 CAVP）、Wycheproof 等在编译后的定义上运行；最长的在孪生函数上运行，少数在内核中运行。[vectors](vectors/) 的每个文件夹列出其来源以及省略或改编的用例 | 对其触及的输入证据强。很少触及长度边界、字节内部结束的字符串或每条错误路径 |
| 外部实现 | 库保存的输出，以及在 Python 包或 OpenSSL 具备该算法时每次运行新生成的随机输入 | 对普通输入覆盖广。库反映的是常见做法，可能比文本更窄或更宽 |
| 外部规格 | 与 verified-garbage、SymCrypt、wychelean 的 Lean 规格之间的[等价性证明](references/)；Cryptol 和 F\* 的规格则在向量上运行 | 在定理指明的输入上（多为整字节和常用参数），误解只有在双方同时犯错时才能幸存 |
| 定理 | 证明文本所断言的内容对定义成立 | 读错的常数、符号或步骤通常会推翻某个逆元、群律或印刷表格；自洽地错下去的解读则能通过 |
| 变异测试 | 每个变异体必须被类型检查器、向量或证明抓住，否则须由文档的 `survivors.tsv` 中某一行解释 | 它衡量的是测试，而非解读 |
| 阅读 | 对照 Lean 阅读条款表的行、文本中陈述条件的句子和整条条款，并穿插植入的错误 | 估计仍有多少问题；发现错误取值的把握远大于发现遗漏条件 |
| 第二文本与模型 | 证明[第二份转写](second/)与第一份相等；在库没有向量的地方，用文本的 Python 模型生成向量 | 能抓住笔误和漏步，但对误解的证据力弱，因为两种表述可能共享同一误解；许多第二文本在含糊处取法相同，且有些[形式相近](DOCUMENTS.md#texts-and-gaps) |

<a id="trusted-base"></a>
## 信任基础

- **T1，文本。** [DOCUMENTS.md](DOCUMENTS.md#texts-and-gaps) 中的副本与勘误表。NIST 的全部 31 份出版物均与印刷页面核对过。三份文档（均非 RFC）未读到完整的勘误列表。
- **T2，大纲。** [clauses.py](tools/clauses.py) 从文本草拟大纲，遗漏部分靠阅读补上。检查能发现编号空缺，但发现不了序列末尾整条缺失，或某条内被 Lean 略过的一句话。
- **T3，Lean。** 三种内核之一（Lean 4.34.1 的内核、con-leche 或 nanoda）必须可靠。陈述中所指名的 Lean 库与 Mathlib 的定义必须具有应有含义。另外两个内核检查所指名定理导入模块的每一条声明。它们分块读取 export，因此还依赖[生成 export 的程序](../../tools/lean/README.md#other-kernels)，其中包括改动了若干行的 Lean 导出器。ML-DSA 的两次求值及依赖它们的一个定理连同其引理，对 con-leche 来说太慢（[basis.txt](lean/Standards/Fips204/basis.txt)）。其余模块（如没有定理导入的孪生函数）只由 Lean 内核检查。有一个内核无法展开的常数 `String.Internal.append` 出现在某些陈述之下；它只出现在 panic 消息里。
- **T4，编译后的代码。** 向量经由 Lean 的编译器、运行时和 C 编译器运行。孪生函数通过 `csimp` 属性替代定义，该属性要求提供相等性证明。`vectors/DOC/sources.tsv` 中的三套向量里，`short` 和 `long` 也会在文档本身的 plain 定义上运行，此时只有被导入文档使用孪生函数；`fast` 则只用孪生函数运行。
- **T5，运行器与转换器。** [lean/Run](lean/Run/) 把向量文件的一行映射为一次调用，把不满足的前提映射为结果 `fail`。[转换器](tools/convert/)读取已发布的文件，并补上这些文件留给文档说明的内容，例如 Monte Carlo 过程、对象标识符，以及非整字节中比特的位置。
- **T6，外部规格。** 固定版本的文件，连同 `cuts.tsv` 中的编辑以及 Lean 4.34.1 对它们的解读；对 SymCrypt 而言，还包括它们导入的 Aeneas 工具链的 Lean 库。这些定理之下的循环上界与 `while` 循环[与 references 一并列出](references/README.md#what-the-theorems-rest-on)。

**循环。** `partial_fixpoint` 产生的定义，内核一视同仁地对待。[共享工具](../../tools/lean/README.md#basistxt)发现的每一个对自然数的递归，都在 `DOC/basis.txt` 中被归类为文本指明的计数，或已被证明终止。第二文本中的两个上界附有证明其足够的定理。FIPS 203 和 204 所允许的采样与签名上限是另外的定义，通过定理与无界循环相联系。

## 局限

- **共同的解读。** 定义、第二文本、Python 模型、转换器和定理陈述都源自本笔记，可能共享同一误解。已发布向量、外部实现、外部规格和 Mathlib 是来自别处的来源。
- **附加的前提。** 许多文本并未对传给哈希函数的值或固定宽度域中的计数设限。此时定义把上限作为假设，有些地方比必要的稍强。
- **未建模的内容。** 计时、秘密擦除、并发以及大多数错误名称都在模型之外。状态按值传递。密钥使用限制写成谓词，而不是函数的输入前提。
- **终止性。** 对拒绝采样和搜索，定理陈述循环何时结束以及返回什么。既不证明在所有输入上终止，也不证明其在实际哈希函数下的概率。
- **未证明的断言。** 包括安全性主张与失效率、Curve25519 与 Curve448 的系数 $A$ 的最小性、一般的 Hasse 界（阶是逐条曲线证明的），以及 RFC 9496 中元素派生的均匀性。
- **来自其他来源的取值。** RFC 9380 中没有的 BLS12-381 的阶与余因子得到了证明。P-192、K-163 与 B-163 取自 FIPS 186-4，secp256k1 取自 SEC 2。
- **内核中的向量。** 数量少且规模小，因为内核求值比特串很慢。大部分测试依赖编译运行。
- **大规模用例。** 不对 GB 级消息做哈希；LMS 与 XMSS 整棵树只建到高度 10；诸如 $2^{36}$ 字节或 $2^{64}$ 比特的上限只通过类型和定理触及。

<a id="testing-the-tests"></a>
## 检验这些检验

**变异测试。** [mutate.py](tools/mutate.py) 每次对 `DOC.lean` 作一处改动：交换运算符、短名称、类型相近的函数或字节序，平移常数，删去一个操作数、检查或赋值，或固定一个条件。随后编译该文件及其在 `lean/Run` 中的模块，运行短向量和一组随机向量，最后构建证明。下表按第一个失败的阶段统计各变异体。

<!-- changes -->

| 判定 | 变异体 | 占比 |
| --- | --: | --: |
| 类型（type） | 109,434 | 55.7% |
| 界（bound） | 23,340 | 11.9% |
| 向量（vectors） | 61,655 | 31.4% |
| 定理（theorem） | 765 | 0.4% |
| 已解释（explained） | 1,365 | 0.7% |

<!-- end -->

*类型*指变异体无法编译，*界*指定义内部的证明失败，通常是下标或长度的证明。这两者揭示的是类型信息，对测试本身说明不多。*定理*指向量通过而某条证明失败，因为改动使该陈述为假。*已解释*统计在 `survivors.tsv` 中有行的变异体。其中多数与原定义等价，即使某个证明脚本会因之失效；另一些超时，例如改动后的循环不终止，此时该行会指出同样失败的定理（若有）。还有一些只收紧了某条向量触及不到的上限，使该上限未被测试。[changes.tsv](results/changes.tsv) 给出每个文件的计数。

**NIST 的 ACVP 文件。** [acvp.sh](tools/acvp.sh) 还整体及逐例运行这些文件，从而统计转换器跳过的内容。

<!-- acvp -->

在 157 个完整文件中的 136,565 个用例里，有 129,633 个运行并通过。

<!-- end -->

其余大多数用例需要本库未提供的东西（TDEA、ANSI X9.31、SP 800-106 的随机化哈希、AES-CCM 的密钥确认），或要哈希 GB 级数据。各向量文件夹中的 README 列出其余部分，以及因文件采用自有约定而只运行某个函数一部分的用例。计数见 [acvp.tsv](results/acvp.tsv)。在总数中，被多份文档使用的文件只计一次，归入运行其最多部分的文档名下。

**阅读。** 对照文本从三个角度阅读 Lean：按条款表的行、按语句、按整条条款，每次都植入错误。这些阅读中发现的错误已在定义和表格中改正。

按行的结果见 [reading.tsv](results/reading.tsv)。[reading.py](tools/reading.py) 随机抽取下表前两行的行。如最后一行所示，遗漏条件很难这样发现。

| 行 | 阅读数 | 发现的植入错误 | 其他问题 |
|---|--:|---|---|
| *defined* 类 | 300 | 40 个中发现 40 个 | 无错误取值；20 行未提及 Lean 所缺的文本条件；37 行对出入的描述不准确 |
| *guidance* 与 *omitted* 类 | 100 | 未植入 | 2 行不准确 |
| 定义要求的行 | 223 | 20 个中发现 20 个 | 一个定义在某种情形下出错；13 行不准确、命名不当或缺少条件 |
| 删去条款中某个条件的行 | 84 | 84 个中发现 43 个 | |

这些语句是含有 "shall"、"should"、"at most" 之类词或数值范围的 13,629 句。逐句在 Lean 中查找（[sentences.tsv](results/sentences.tsv)）未发现错误取值。其中 6,049 句不对取值施加条件，5,208 句得到执行，1,971 句在某行中声明为省略或交由调用者处理，401 句缺失。除植入的外，这些缺失语句归入 183 组，每组一次修正即可解决：119 句已定义，64 句在相应行中说明。此前移除的 82 个条件中，找到 53 个；在 Lean 或表格别处完全没有出现其名称的 67 个条件中，找到 38 个。

最后，逐条对照 Lean 与行两遍通读了每份文本（[clauses.tsv](results/clauses.tsv)）。除取值条件外，这些阅读还统计可选情形、常数、注册表、替代过程，以及比文本更宽或更窄的前提。两次分别列出 1,616 项与 1,776 项；第二份清单中的 1,250 项也在第一份中。去重并把第一份清单中 87 项并入其他项之后：737 项已定义，974 项在行中说明，209 项原本存在，133 项并非缺口。其中两处是错误取值，分别在 RFC 8439 的一项建议和 RFC 9420 根部的父哈希中。对事先移除的 57 项，两次阅读分别发现 49 项与 48 项，合计 52 项；其中语句阅读漏掉的 28 项里，找到了 23 项。

估计有 80 至 170 个此类项目既未定义也未在行中说明。下限取自两份清单的交集，会低估两次阅读共同漏掉的部分；上限取自植入的项目。该估计只覆盖这些阅读所统计的内容。语句阅读的比率提示另有 100 至 140 组，而实际计数时，条款阅读发现的项目数量是其十倍以上。

**见证。** 主定理的假设被证明是可满足的，例如[一对 ML-KEM-512 密钥与误差界内的密文](theorems/Theorems/Fips203.lean)、[一个含三个素因子的 RSA 密钥](theorems/Theorems/Rfc8017/Keys.lean)，以及[所有已注册参数下的 HSS 密钥](theorems/Theorems/Rfc8554/Hierarchy.lean)。

**植入错误。** [controls.sh](tools/controls.sh) 植入审计、条款检查和向量运行器必须抓住的错误。对外部规格的小改动（`references/*/mutants`）每一处都必须推翻某条等价性证明。Cryptol 与 F\* 的运行以错误答案开场，其中任何一个都不许通过。

## 阅读指南

要判断一份文档，先读 [Basic.lean](lean/Standards/Basic.lean) 及该文档导入的模块，再对照文本读 `DOC.lean` 以及（若存在）`DOC/Requirements.lean`，手边备好 `clauses.tsv` 中的出入说明。*guidance* 或 *omitted* 类的行标出在 Lean 中没有对应物的内容。`vectors/DOC` 中的 README 说明外部来源覆盖了什么，`lean/Run/DOC.lean` 说明它们如何被应用，`survivors.tsv` 说明每项测试漏掉了什么。还应阅读条款表指名的陈述及其所添加的定义。证明、孪生函数和引理可以跳过。

<a id="running-the-checks"></a>
## 运行检查

| 命令 | 阶段 |
|---|---|
| `./check.sh quick [DOC…]` | 搜索 `sorry`、`axiom` 等词；构建 `lean/`；审计公理以及 partial、opaque、unsafe 或未经证明编译为其他代码的常数；条款表；短向量与随机向量 |
| `./check.sh one [DOC…]` | 再加上内核中的向量、定理、植入错误、按 `basis.txt` 检查循环、按 `claims.lock` 检查陈述、全部向量、第二文本，以及 Lean 内核对编译文件的第二遍检查 |
| `./check.sh full [DOC…]` | 同上，但从无警告的干净构建开始；在 Lean 4.33.1 下检查定义；以及 con-leche 与 nanoda。不带 `DOC` 时，还按[允许清单](lean/basis.txt)检查导入、记号和实例，以及 Forms 与 references |
| `./check.sh mutants [DOC…]` | 变异测试 |
| `references/mutants.sh`、`references/run/run.sh` | 对外部规格的改动，以及 Cryptol 与 F\* 的运行 |
| `tools/acvp.sh FOLDER [DOC…]` | NIST 的 ACVP 文件，逐例运行；`FOLDER` 是 `VECTORS/sources` 下的 `gen-val/json-files` |

不带 `DOC` 时，`one` 作用于 FIPS 202，其余级别作用于全部文档，同时检查这些页面的链接和表格。`check.sh` 遵循[本仓库的形式](../../tools/check/README.md)，每阶段打印一行，以 PASS、FAIL 或 INCOMPLETE 结束。[check-full.txt](results/check-full.txt) 是全量文档上 `full` 的记录。它分段运行，另外两个内核会跳过与已接受 export 哈希相同的每个 export（`PASSED` 指明文件夹，供 [`--passed`](../../tools/lean/README.md#other-kernels) 使用）。

本笔记保留大向量文件的样本。[fetch-vectors.py](tools/fetch-vectors.py) 从公开来源把完整文件抓取到一个文件夹；若 `VECTORS` 指向该文件夹，运行即包含这些文件。表中的计数来自这样的运行。证明检查使用本仓库的[共享工具](../../tools/lean/README.md)，其页面说明了它们不能证明什么。
