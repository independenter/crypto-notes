# 环境要求

这些定义除 Lean 4.34.1（[lean-toolchain](lean/lean-toolchain)，由 [elan](https://github.com/leanprover/elan) 安装）或 4.33.1 之外不需要任何东西。检查运行在 Linux 的 x86-64 或 AArch64 上，并需要本仓库的 [tools](../../tools/) 就位。以下命令针对 Ubuntu 24.04，均在本目录中执行。

    sudo apt-get install --no-install-recommends elan python3 python3-venv openssl rsync git curl ca-certificates zstd
    python3 -m venv venv && . venv/bin/activate && pip install -r tools/requirements.txt
    (cd theorems && lake exe cache get)    # Mathlib，版本见 lake-manifest.json；check.sh 会在需要时执行此步

`full` 使用的另外两个证明内核 con-leche 和 nanoda 随 Lean 4.35.0 提供，其摘要见 [tools/lean](../../tools/lean/README.md#other-kernels)。

    r=lean-4.35.0-linux    # AArch64 上为 lean-4.35.0-linux_aarch64
    curl -fsSLO https://github.com/leanprover/lean4/releases/download/v4.35.0/$r.tar.zst
    grep -qF "$r.tar.zst | \`$(sha256sum < $r.tar.zst | cut -c1-64)" ../../tools/lean/README.md && tar xf $r.tar.zst
    export LEAN435=$PWD/$r

完整的向量文件按固定版本来自 ACVP-Server、Wycheproof、cryptography_vectors 以及 [fetch-vectors.py](tools/fetch-vectors.py) 中的其他来源。抓取来源约需一刻钟和 16 GB，文件本身占 1.1 GB。

    python3 tools/fetch-vectors.py ~/vectors && export VECTORS=~/vectors

| 命令 | 所需条件 |
|---|---|
| 在 `lean/` 中执行 `lake build` | Lean |
| `./check.sh quick`、`tools/table.py` | 还需 Python 3.11 或更高版本及[两个包](tools/requirements.txt)，以及 OpenSSL 3.0 或更高版本 |
| `./check.sh one`、`./check.sh mutants` | 还需 Mathlib 和 rsync |
| `./check.sh full` | 还需 `LEAN435`、Lean 4.33.1、`VECTORS`，以及对 [references](references/README.md) 而言，网络与 [tools/aeneas](../../tools/aeneas/) |
| `tools/acvp.sh` | `VECTORS` 下的 `sources` 文件夹，以及 `quick` 所需条件 |
| `references/mutants.sh` | 该 references 文件夹中已完成的 `check.sh` |
| `references/run/run.sh` | Cryptol，或 F\* 配 OCaml，版本见[所列版本](references/README.md#specifications-in-other-languages) |

`JOBS` 限制同时构建的文件数，默认 4 个，每个约 1.5 GB。`HEAVY` 限制在内核中求值向量的文件数，默认 1 个，最高约 8 GB。scrypt、Argon2 和 OPAQUE 的单条向量约需 3 GB。在全部文档上，`quick` 在 4 核上约半小时完成；`full` 不含 references 约需 32 处理器小时；另外两个内核在 12 核上约增加 70 分钟。本库各阶段在[记录](results/check-full.txt)中的峰值约为 35 GB。`build/verified-garbage` 阶段若不以六个 nanoda 线程单独运行，需要超过 57 GB（`ONLY=build/verified-garbage NANODA=6 ./check.sh full`，或按 [references](references/README.md#how-to-check) 中的做法）；其余阶段保持 nanoda 的单线程。

若系统已安装，部分随机测试还会与 Perl 的 Digest::SHA、Python 包 cypari 2.5.7、ecdsa 0.19.2、aioquic 1.7.2、Bouncy Castle 1.87（`BCPROV` 指定其 bcprov jar，需要 JDK），以及一个 `ssl` 模块带 OpenSSL 3.5 的 Python（用于 RFC 10024）作比较。由于向量包含已保存的输出，检查无需这些工具即可运行。`vectors/DOC/` 下生成此类输出的 programs 需要 Go、Rust、Node、Zig、JDK 或 C++ 编译器，所用库版本见各文件夹的 README。
