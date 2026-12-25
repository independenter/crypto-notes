# AGENTS.md — crypto-notes 学习仓库公约

本仓库是 [anthropics/crypto-notes](https://github.com/anthropics/crypto-notes) 的学习 fork。上游是 222 篇编号的密码学研究笔记草稿（不接受 PR 与 Issue，内容未经同行评审）；本 fork 自己的产出只有两类：`learn/` 学习区，以及 `notes/` 里以 `*_zh.md` 兄弟文件形式存放的中文译文。助手在本仓库工作时遵守以下公约。

整体学习路线与三个推荐入口见 [learn/crypto-notes-study-guide.md](learn/crypto-notes-study-guide.md)。

## 目录结构

```
crypto-notes/
├── notes/                      # 上游研究笔记（222 篇，编号 NNNNNN-slug）—— 视为只读
│   └── 000014-standards/       # 例：每篇自成一个项目，常见结构如下
│       ├── README.md           # 解决的问题、做法、代价（四层读法第一层）
│       ├── writeup|tour|spec/  # 解读与规格（各篇命名不一，以该篇 README 为准）
│       ├── code/               # Rust 实验代码（非常时间、不清理密钥，不可用于生产）
│       ├── lean/               # Lean 规格与证明；lean-toolchain 固定版本
│       ├── vectors/            # 测试向量与生成程序
│       ├── check.sh            # 验证入口：quick | one | full | mutants | timing（各篇子集不同）
│       ├── *_zh.md             # ← 自己加的中文译文，与英文原件同目录同主名
│       └── tools/              # 该篇自带脚本与依赖清单（如 requirements.txt）
├── tools/                      # 各篇共享的检查工具（check / lean / aeneas / mutate / ct）—— 只读
├── learn/                      # 学习区：唯一可自由新增的地方
│   ├── crypto-notes-study-guide.md   # 总指南：项目定位、知识分支、入口、四层读法、国密路线
│   ├── NNNNNN-slug/            # 每篇笔记一个学习工作区，目录名与 notes/ 完全同名
│   │       ├── YYYY-MM-DD.md   # 学习日志：一天一个文件
│   │       ├── TODO.md         # 时间盒计划 + 进度表 + 待解疑问
│   │       ├── Main.lean       # 入口：跑官方例子与最小试验（#eval / #check / #reduce）
│   │       ├── Demo.lean       # 练习：主定义（≈ 上游 lean/Standards/DOC.lean）
│   │       ├── Demo/Fast.lean  # 练习：加速孪生 + @[csimp]（≈ 上游 DOC/Fast.lean）
│   │       ├── lakefile.toml   # [[require]] 以相对路径引入 notes 里的 lean 包
│   │       ├── lean-toolchain  # 与所读笔记 lean/lean-toolchain 一致（Lake 生成，需提交）
│   │       ├── lake-manifest.json  # Lake 生成，需提交（锁依赖）
│   │       └── lean.code-workspace
│   ├── gmtNNNN-slug/           # 国密标准转写工作区（gmt0002-sm4 / gmt0004-sm3 / gmt0003-sm2 / …）
│   │                           # 结构同上，另加 DOC/clauses.tsv（条款表，departure 记录 OCR 错与文本笔误）；
│   │                           # 先用 Python 参考实现验证 KAT 再落 Lean；子工作区可互相 require（如 SM2 require SM3）
│   │                           # 四件套：DOC.lean + DOC/Lemmas.lean + DOC/Fast.lean（@[csimp]）+ DOC/Kernel.lean；
│   │                           # 256 位点乘等 decide +kernel 归约超内存时可用 native_decide，但须在 Kernel 与日志中诚实记录
│   │                           # 每区配 check.sh：./check.sh = python3 -I ref/*_ref.py + lake build（python3/lake 都取 WSL 登录 shell 的 PATH）
├── english/                    # 英语学习程序（Streamlit）：术语 + 双语句子词库
│   ├── app.py                  # 入口：python -m streamlit run app.py
│   ├── .streamlit/config.toml  # 主题（墨绿主色 + 深色侧边栏）
│   └── data/                   # terms.json（术语）/ sentences.json（双语句子）；progress.json 为「已掌握」记录，程序自动写
└── AGENTS.md
```

## 修改边界

1. `notes/` 与 `tools/` 的英文原件一律不改、不删、不重排；译文只能加 `*_zh.md` 兄弟文件，文件头注明对应原件与所读版本。
2. 学习产出（日志、TODO、练习代码、对照笔记）只进 `learn/`，不混进 `notes/`。
3. Git：`main` 跟踪 `origin/main`（自己的 fork）；`git fetch upstream` 拉源仓库更新；日常 `git push` 只推 fork。上游不接受 PR/Issue，不要向上游提交。
4. `.lake/` 是构建产物，由 `learn/.gitignore` 统一忽略，不提交。

## 新开一个学习工作区（代码怎么写）

以 `learn/000014-standards/` 为模板；纯理论型笔记（没有 `lean/`）跳过 Lean 工程，只写日志。

1. **建目录**：`learn/NNNNNN-slug/`，名字与 `notes/` 下对应目录完全一致。
2. **Lean 工程**：
   - `lakefile.toml` 用相对路径引入该笔记的 lean 包，`leanOptions` 关闭 `autoImplicit`（与上游一致，防止漏写 `open` 时类型被静默当成隐式参数）：

     ```toml
     name = "learn-NNNNNN-slug"
     defaultTargets = ["Main"]
     leanOptions = {autoImplicit = false}

     [[require]]
     name = "standards"           # 包名以该笔记 lean/lakefile.toml 为准，勿照抄
     path = "../../notes/NNNNNN-slug/lean"

     [[lean_lib]]
     name = "Main"
     ```

   - `lean-toolchain` 抄该笔记 `lean/lean-toolchain` 的版本（当前 `leanprover/lean4:v4.34.1`），不要自选版本。
3. **练习代码怎么写**：
   - 从该笔记 `README.md` 的例子入手写 `Main.lean`，逐行中文注释；引用定义写完整路径 + 行号 + 条款号（如 `lean/Standards/Fips202.lean:232`，FIPS 202 §6.1）。
   - 仿写实现对齐上游分层：主定义放 `Demo.lean`（小步骤、逐条照抄），加速孪生放 `Demo/Fast.lean`，用 `@[csimp] theorem ones_eq : @Demo.f = @f` 连接；文件头注释说明对应上游哪个文件。
   - `import` 必须在文件最前；拆成多文件后先 `lake build` 再 `lake env lean Main.lean`（跨文件要从 `.olean` 加载）。
   - 命名空间歧义：不同文档可能有同名定义（`Fips186` 与 `Fips202` 都有 `SHA3_256`），不要同时 `open`。
4. **验证**：
   - 自己的试验：`lake env lean Main.lean`（或 `lake build`）。
   - 跑笔记的检查：`./check.sh quick <DOC>`（单文档）。`full` 峰值内存约 35 GB，本机不跑；`one` / `mutants` 需 Mathlib 缓存与 rsync，按需再装。
5. **卡住时**：在 `Main.lean` 写最小 `#check` / `#eval` 试验；读定义只看 `DOC.lean` + `DOC/clauses.tsv`，第一轮跳过证明、`Fast` 孪生、`Lemmas`。

## 学习笔记规则

- **文件组织**：日志按日期命名 `YYYY-MM-DD.md`，一天一个文件；跨天计划与进度放 `TODO.md`；跨篇结论与路线调整沉淀回 `learn/crypto-notes-study-guide.md`。
- **每读一份标准/一篇笔记，产出五件套**：
  1. 证据等级（A/B/C/D）与缺口（来自 `DOCUMENTS.md`）；
  2. `clauses.tsv` 的 clause / kind / departure 三列通读记录；
  3. 一条自己的映射笔记（如 SM3 的哪一步 ≈ FIPS 180-4 哪一条，差异在哪）—— 这是主线产出；
  4. 一条向量实例：输入怎么编码、期望输出是什么；
  5. 踩坑与概念澄清，写清「纠正了什么理解」。
- **TODO 规则**：时间盒以小时计（H01–Hnn），一轮学习不超过 24 小时；进度表四列（计划小时 / 实际用时 / 完成日期 / 备注）；未完成就顺延并注明原因，不硬凑进度；末尾留 3 条「待解疑问」。
- **写作规范**：中文行文，术语保留英文原文（clause table、Fast 孪生、`@[csimp]` 等），首次出现给一次解释；表格优先，结论放段首；`learn/` 链接到 `notes/` 用相对路径 `../../notes/NNNNNN-slug/...`。

## 英语学习程序（learn/english/）

为英语较弱的读者配合 000014 学习英语：`cd learn/english && python -m streamlit run app.py`。三种模式：术语表（分类多选 + 搜索 + 隐藏英文自测 + 「已掌握」勾选）、术语自测（中→英 / 英→中双向四选一，优先考没掌握的）、双语句子（先读英文再开译文，可切换先中文回想英文，附语言点与来源）。

- 词库就是 `data/terms.json` 与 `data/sentences.json`（术语 10 类、句子 6 类，分类名即页内 pills）：学新文档时往里加该文档的术语和典型句子（句子必须摘自仓库真实的英文原件并注明 `src` 来源，`zh` 可借用对应 `*_zh.md` 的译文）；词条按 `en` 精确去重，已有条目优先。
- 术语条目遵循全仓库约定：术语保留英文，`note` 字段给中文解释，首次出现的译法附英文原文。
- 「已掌握」记录写在 `data/progress.json`（程序自动生成与更新），自测默认优先出没掌握的题。
- 纯本地工具，无账号无数据库，不引入其他依赖（仅 streamlit）；词库改动后约 1 小时内缓存自动失效，立即生效可重启程序。

## 环境

Lean 工具链经 elan 安装（v4.34.1）；`ELAN_HOME` 必须在安装 elan 之前设置，且每个使用 lean/lake 的会话都要带上。`check.sh quick` 另需 Python 依赖，见对应笔记 `tools/requirements.txt`。机器相关的实测细节（安装步骤、国内加速下载、内存限制）记录在学习日志里，以 `learn/000014-standards/2026-12-23.md` 为最早参考；换机器或重装时更新到当日日志，不要回写本文件。
