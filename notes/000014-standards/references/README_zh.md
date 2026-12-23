# 与外部规格的一致性

下面三个文件夹各自证明：本库的定义与另一项目的同一文档 Lean 规格，在定理所指明、并汇总于[下表](#what-is-proved)的输入上相等。在这些输入上，误解只有在双方同时犯错时才能幸存。若外部定义接受的输入较少、给循环设了上界或提供了默认值，定理会写明条件。陈述通过 [Basic](../lean/Standards/Basic.lean) 中的转换从字节转到比特。

| 文件夹 | 外部规格 | 除 Lean 4.34.1 与 [`LEAN435`](../REQUIREMENTS.md) 外还需 |
|---|---|---|
| [verified-garbage](verified-garbage/Agree/) | [pyca/verified-garbage](https://github.com/pyca/verified-garbage)，`lean/VerifiedGarbage/Spec` | Mathlib |
| [symcrypt](symcrypt/Agree/) | [microsoft/SymCrypt](https://github.com/microsoft/SymCrypt)，`SymCRust/lean/Spec` | Mathlib、Aeneas |
| [wychelean](wychelean/Agree/) | [rozbb/wychelean](https://github.com/rozbb/wychelean)，`Wychelean` | Mathlib |

wychelean 紧贴文本，与文本并排阅读很惬意。它触及另外两者未及之处：SHA-2 与 ML-DSA 中任意比特数的字符串、所有宽度上的 KECCAK-p、TurboSHAKE，以及由群律定义的 X25519。它的 Keccak、SHA-3 与 ML-KEM 改编自 SymCrypt，因此在这些地方两者算作同一种解读；它的 TurboSHAKE 与 ML-DSA 也使用同一个海绵结构。

<a id="how-to-check"></a>
## 如何检查

    NANODA=6 verified-garbage/check.sh
    symcrypt/check.sh
    wychelean/check.sh

每个脚本都会抓取外部文件、构建，并对它们运行本仓库的[证明检查](../../../tools/lean/README.md)，方式与对本库文件相同（公理、按 `basis.txt` 检查循环、按 `claims.lock` 检查陈述、在 Lean 内核及另外两个内核中各重放一遍）。`NANODA` 是 nanoda 的线程数。取六时，第一项检查约需 3.4 处理器小时和 23 GB；取默认的单线程时，需要超过 57 GB。另有脚本 `mutants.sh FOLDER`，把 `FOLDER/mutants` 中的细小错误改动施加到外部文件上。每一处改动都必须推翻某条证明。`mutants` 的一行给出固定版本文件中的位置以及要放入的文本。

## 固定了什么

`pins.tsv` 给出每个外部文件的仓库、提交和 SHA-256。verified-garbage 的文件为 Lean 4.36 编写，可原样构建。SymCrypt 的文件为 Lean 4.31 编写，导入 Aeneas 的 Lean 库，[tools/aeneas](../../../tools/aeneas/get.sh) 将其固定并移植到 Lean 4.34.1。在无网络的机器上，`ARCHIVE` 以空格分隔指定它所需的两个归档。`symcrypt/cuts.tsv` 从 SymCrypt 文件中删去五个没有定义使用的引理和两个求值示例。

wychelean 的文件取自其主分支，再加上固定提交处尚属拉取请求的 ML-DSA。它们为 Lean 4.36 编写。`wychelean/cuts.tsv` 不触及任何定义：它替换两段简短证明，给约束下标的 tactic 增加一条引理，并删去两个求值示例和一处引理导入。

<a id="what-the-theorems-rest-on"></a>
## 定理所依赖的基础

这些定理只使用 Lean 的三个标准公理，不用其他公理。某些外部定义给循环设了上界，有些则带有 `while` 循环。

- **作为参数的上界。** verified-garbage 中的 FIPS 203 算法 7、FIPS 204 算法 7 与 29 至 31（[Loops](verified-garbage/Agree/Loops.lean)）、RFC 6979 的步骤 h，以及 Diffie-Hellman 密钥搜索，都把上界作为参数，定理对所有上界作全称量化。它的 RSA 密钥生成读取一个有限长的随机八位组串，定理对任何足够长的串成立。
- **足够用的上界。** 在 verified-garbage 中，RFC 7253 的 `ntz` 对 `n` 至多折半 `n` 次，Miller-Rabin 检验的一轮平方次数少于候选数的比特数，FIPS 204 算法 21 的内层循环预先算出遍数。[Rfc7253](verified-garbage/Agree/Rfc7253.lean)、[Primality](verified-garbage/Agree/Fips186/Primality.lean) 和 [Encoding](verified-garbage/Agree/Fips204/Encoding.lean) 证明这些上界足够。
- **Aeneas 区间中的上界。** SymCrypt 的定义从 Aeneas 取得字节类型和三种循环区间类型。对区间上的循环，它按区间算出一个停止步数。[Ranges](symcrypt/Agree/Ranges.lean) 证明该步数对每一种区间的每个取值都足够。
- **Lean 的 `while`。** SymCrypt 与 wychelean 中的 FIPS 203 算法 7，以及 wychelean 中的 FIPS 204 算法 7、21 和 29 至 31，都带有 `while` 循环；Lean 通过偏函数 `repeatM` 定义它。内核关于它的唯一事实是：若存在，它是循环体的一个不动点。这在循环结束处确定了它的值；在别处，依赖它的定理不作任何断言。算法 21 的循环总会结束。
- **Lean 的迭代器。** wychelean 中 FIPS 197 的逆密码用迭代器列出各轮；当循环非良基时，迭代器的值是不透明的。Lean 的库证明了这一处的良基性。

<a id="what-is-proved"></a>
## 已证明的内容

「对方的」指外部定义，「我们的」指本库的定义。由于外部规格是为实现而写，有些省略了选项，或把长度检查留给调用者。最后一列标明定理的边界。哈希函数*一致*是指它们在字节上给出相同的摘要。在 RFC 8032 中，*带余因子*（multiplied）的方程含余因子，而*朴素*（plain）的方程不含。

| 文档 | 外部 | 定理 | 输入 |
|---|---|---|---|
| FIPS 202 | verified-garbage | [Fips202](verified-garbage/Agree/Fips202.lean) | 整字节上的 SHA-3 与 SHAKE；宽度 1600 的步映射与 KECCAK-f；速率为整字节的海绵 |
| FIPS 202 | SymCrypt | [Fips202](symcrypt/Agree/Fips202.lean) | 所有比特串上的 SHA-3、SHAKE 与 RawSHAKE；宽度 1600、至多 24 轮的 KECCAK-p；容量低于 1536 |
| FIPS 202 | wychelean | [KECCAK-p](wychelean/Agree/Fips202/Permutation.lean)、[海绵、SHA-3、SHAKE](wychelean/Agree/Fips202.lean)、[其增量海绵](wychelean/Agree/Fips202/Stream.lean) | 所有七种宽度、任意轮数的 KECCAK-p；宽度 1600、任意速率的海绵；所有比特串上的 SHA-3 与 SHAKE；任意若干次 absorb 后接任意若干次 squeeze |
| RFC 9861 | wychelean | [KP、TurboSHAKE128、TurboSHAKE256 及其增量接口](wychelean/Agree/Rfc9861.lean) | 所有消息、分隔符与长度；对方没有默认分隔符，也没有 KangarooTwelve |
| FIPS 180-4 | verified-garbage | [填充、解析、消息调度、压缩、七个哈希函数](verified-garbage/Agree/Fips180.lean) | 整字节消息，长度低于 $2^{64}$ 或 $2^{128}$ 比特 |
| FIPS 180-4 | wychelean | [填充、解析、消息调度、压缩、SHA-256、SHA-512](verified-garbage/Agree/Fips180.lean) | 所有低于 $2^{64}$ 或 $2^{128}$ 比特的比特串 |
| RFC 2104 | verified-garbage | [对任何一致哈希函数的 HMAC](verified-garbage/Agree/Rfc2104.lean) | 哈希函数容许范围内的密钥与文本 |
| FIPS 198-1 | verified-garbage | [HMAC，以及对 FIPS 180-4 每个函数的 HMAC](verified-garbage/Agree/Fips198.lean) | 同上，限整字节 |
| RFC 5869 | verified-garbage | [Extract、T、Expand 及其拒绝](verified-garbage/Agree/Rfc5869.lean) | 文本容许的全部输入 |
| RFC 7693 | verified-garbage | [常数、字、G、F、填充、BLAKE2b、BLAKE2s、第 4 节各函数](verified-garbage/Agree/Rfc7693.lean) | 2.1 容许的所有密钥、摘要与消息长度（对方不检查）；对方没有对象标识符 |
| RFC 9106 | verified-garbage | [输入范围、H'、GB、P、G、索引、遍数、标签](verified-garbage/Agree/Rfc9106.lean) | 三种类型，3.1 容许的全部输入 |
| RFC 7748 | verified-garbage | [解码、编码、阶梯、X25519、X448、基点](verified-garbage/Agree/Rfc7748.lean) | 所有 32 或 56 字节的串 |
| RFC 7748 | wychelean | [曲线与扭曲线、解码、编码、X25519、公钥](wychelean/Agree/Rfc7748.lean) | 所有 32 字节的串。对方将其表示为 Mathlib 点群中的倍数，在曲线上或任一非平方数对应的扭曲线上 |
| FIPS 203 | verified-garbage | [算法 3 至 18 及 7.2 的检查](verified-garbage/Agree/Fips203.lean) | 三组参数，所有长度正确的输入。对方的算法 7 在给定迭代次数后停止：对方的每个结果都是我们的结果，而我们的每个结果在足够大的上界下也是对方的结果 |
| FIPS 203 | SymCrypt | [算法 3 至 6 与 8 至 12](symcrypt/Agree/Fips203/Arithmetic.lean)、[XOF 与算法 7](symcrypt/Agree/Fips203/Sampling.lean)、[算法 13 至 21 与密钥检查](symcrypt/Agree/Fips203.lean) | 三组参数，算法 7 结束的所有输入（否则对方没有规定值）；一次 Absorb 调用；非 NULL 的随机字节 |
| FIPS 203 | wychelean | [算法 3 至 6 与 8 至 12](wychelean/Agree/Fips203/Arithmetic.lean)、[XOF 与算法 7](wychelean/Agree/Fips203/Sampling.lean)、[算法 13 至 21 与密钥检查](wychelean/Agree/Fips203.lean) | 三组参数，长度正确且算法 7 结束的所有输入；非 NULL 的随机字节。对方没有密钥对检查 |
| FIPS 204 | verified-garbage | [记号、算法 9 至 28](verified-garbage/Agree/Fips204/Encoding.lean)、[29 至 34](verified-garbage/Agree/Fips204/Sampling.lean)、[35 至 48](verified-garbage/Agree/Fips204/Arithmetic.lean)、[1 至 3 与 6 至 8](verified-garbage/Agree/Fips204.lean) | 三组参数、整字节消息及所有其他长度正确的输入，循环上界同 FIPS 203（也是附录 C 的上限）。对方把长度检查留给调用者，没有预哈希，也没有算法 49 |
| FIPS 204 | wychelean | [记号、算法 9 至 28](wychelean/Agree/Fips204/Encoding.lean)、[29 至 34](wychelean/Agree/Fips204/Sampling.lean)、[35 至 48](wychelean/Agree/Fips204/Arithmetic.lean)、[1 至 3 与 6 至 8](wychelean/Agree/Fips204.lean) | 三组参数、任意比特串消息，以及所有其他长度正确且循环结束的输入；算法 12 限整字节，系数与提示的编码在文本范围内；非 NULL 的随机字节。对过长的上下文串，对方的验证按印刷方式给出 ⊥，我们给出 false。对方没有预哈希、没有以 μ 为输入的形式，也没有算法 49 |
| FIPS 197 | verified-garbage | [域、S 盒、变换、密钥扩展、密码与逆密码](verified-garbage/Agree/Fips197.lean) | 所有分组、密钥调度与轮数；16、24 或 32 字节的密钥 |
| FIPS 197 | SymCrypt | [同上，以及等价逆密码](symcrypt/Agree/Fips197.lean) | 三种尺寸的所有分组、密钥与密钥调度 |
| FIPS 197 | wychelean | [域、S 盒、变换、密钥扩展、密码与逆密码](wychelean/Agree/Fips197.lean) | 其分组为 128 位的 Rijndael：所有分组、密钥调度与轮数；16、24 或 32 字节的密钥 |
| SP 800-38A | verified-garbage | [ECB、CBC、CFB、OFB、CTR、递增函数与计数器分组](verified-garbage/Agree/Sp80038a.lean) | 整字节上的任意密码与整字节非空消息；CFB 的段为 8 比特或一个分组；CTR 的分组与计数器为 128 位；ECB 基于其 TDEA。对方还接受空消息以及 CFB 中较短的末段 |
| SP 800-38A 增补 | verified-garbage | [CBC-CS1 与 CBC-CS2，对照其 CBC](verified-garbage/Agree/Sp80038aAdd.lean) | 仅 128 位的整分组，因为对方没有密文窃取 |
| SP 800-38B | verified-garbage | [子密钥、填充、链接、CMAC、VER](verified-garbage/Agree/Sp80038b.lean) | 64 或 128 位上的任意密码、整字节的消息与 MAC、至多一个分组的 MAC；VER 即与其 MAC 的比较 |
| RFC 4493 | verified-garbage | [子密钥、填充、AES-CMAC、截断、Verify_MAC](verified-garbage/Agree/Rfc4493.lean) | 所有密钥与消息；截断到整字节 |
| SP 800-38C | verified-garbage | [长度条件、格式化、计数器分组、两个过程](verified-garbage/Agree/Sp80038c.lean) | 128 位上的任意密码、附录 A 的函数，以及 A.1 容许的所有输入；对方不检查长度，且把标签拆开。双方都接受空载荷，而 6.2 的步骤 1 按字面拒绝它 |
| SP 800-38D | verified-garbage | [inc、product、GHASH、GCTR、GCM-AE、GCM-AD、AES-GCM](verified-garbage/Agree/Sp80038d.lean) | 整字节、受支持长度与七种标签长度；对方不检查长度，且多容许六种标签长度 |
| FIPS 186-5 | verified-garbage | [B.1、试除、Miller-Rabin](verified-garbage/Agree/Fips186/Primality.lean)、[RSA 素数与密钥](verified-garbage/Agree/Fips186/Keys.lean)、[转换、5.4、ECDSA、EdDSA](verified-garbage/Agree/Fips186.lean) | A.1.3 不含步骤 4.3 与 5.3 模 8 的剩余类，长度从 2048 到 8192 比特、步长 128，指数低于 $2^{32}$：在对方使用的串上，对方的每个素数与密钥都是我们的。对方会替换越界的基，至少运行 16 轮，并在 $5(nlen / 2)$ 个候选后放弃。ECDSA 限于余因子为 1 的素域，对所有比特串与哈希函数；确定性签名输出失败时，对方换下一个 $k$。PSS 仅用 MGF1，EdDSA 同 RFC 8032。对方没有可证明素数、辅助素数、Lucas 检验、A.3.1、A.3.2 或 HashEdDSA |
| SP 800-186 | verified-garbage | [P-192 至 P-521 与 secp256k1、群律、求逆、转换、验证、压缩](verified-garbage/Agree/Sp800186.lean) | 素域上的 Weierstrass 曲线，坐标为其长度的串。对方没有余因子，且省略了乘以 n，因此完整验证只针对素数阶曲线 |
| SEC 1 | verified-garbage | [转换、点编码、密钥对、验证、Diffie-Hellman、ECDSA](verified-garbage/Agree/Sec1.lean) | 同样的曲线、所有串、范围内的密钥与一致的哈希函数，且 $n$ 不是 2 的幂。对方的密钥未压缩，签名只执行循环的一轮，解压时对 $y = 0$ 拒绝八位组 03，与 SP 800-186 相同 |
| SP 800-56A | verified-garbage | [参数、验证、密钥对、$\mathrm{GF}(p)$ 上的 Diffie-Hellman 原语与方案](verified-garbage/Agree/Sp80056a/FFC.lean)、[曲线上的同样内容](verified-garbage/Agree/Sp80056a/ECC.lean) | 所有 $p$ 为奇数的参数与上述曲线，范围内的密钥、所有公钥；方案即其原语后接任意密钥派生。其密钥搜索是 5.6.1.1.4 在获批参数上的做法，以「候选减一」作为随机串，并对候选数设上界。对方没有 MQV、二进制曲线、密钥派生或密钥确认 |
| RFC 3526 | verified-garbage | [素数、生成元、指数长度](verified-garbage/Agree/Rfc3526.lean) | 2048 至 8192 位的各群 |
| RFC 7919 | verified-garbage | [群、对端检查、客户端最后一步、指数范围](verified-garbage/Agree/Rfc7919.lean) | 五个群，以及检查所用的所有数值。对方没有协商，取指数 1，且不设置短指数的首位 |
| RFC 8017 | verified-garbage | [转换、原语、密钥检查](verified-garbage/Agree/Rfc8017/Primitives.lean)、[MGF1 与四种方案](verified-garbage/Agree/Rfc8017.lean) | 有效或无效的双素因子密钥，模数为 512 至 8192 位的奇数，指数为 3 至 $2^{33}-1$ 的奇数，超过则对方拒绝；在其限制内所有一致的哈希函数。对方会扣留公钥无法还原的结果，而任何密钥对都不会导致这种情况。PKCS1-v1_5 解密拒绝填充时，对方给出一条派生消息 |
| RFC 5116 | verified-garbage | [四种算法，对照其 GCM 与 CCM](verified-garbage/Agree/Rfc5116.lean) | 第 5 节限制内的所有密钥与输入；对方没有接口、nonce 构造或注册表 |
| RFC 8018 | verified-garbage | [INT、F、PBKDF2 及其拒绝，也在 HMAC 之上；HMAC 与 AES-CBC 方案](verified-garbage/Agree/Rfc8018.lean) | 任意伪随机函数及其限制内的所有输入。对方还接受 $c = 0$ 与 $dkLen = 0$，没有 PBKDF1、填充、PBES1、PBES2、PBMAC1 或语法 |
| SP 800-132 | verified-garbage | [Int、T、PBKDF 及其错误指示，对照其 PBKDF2](verified-garbage/Agree/Sp800132.lean) | 正的 C、整字节盐、任意比特数的密钥；基于 FIPS 180-4 时，口令为整字节。C = 0 时文本给出全零，对方给出 C = 1 时的密钥 |
| RFC 7914 | verified-garbage | [参数、Salsa20/8 核心、scryptBlockMix、Integerify、scryptROMix、scrypt 及其拒绝](verified-garbage/Agree/Rfc7914.lean) | 所有参数，以及 SHA-256 限制内的所有口令与盐 |
| RFC 5297 | verified-garbage | [记号、计数器、S2V、CTR、SIV-ENCRYPT、SIV-DECRYPT、基于 nonce 的形式](verified-garbage/Agree/Rfc5297.lean) | 整字节、32、48 或 64 字节的密钥、至多 126 串关联数据；对方接受任意数量 |
| RFC 7253 | verified-garbage | [记号、HASH、Offset_0、OCB-ENCRYPT、OCB-DECRYPT、带 AES 的 OCB](verified-garbage/Agree/Rfc7253.lean) | 整字节、至多 15 字节的 nonce、至多 16 字节的标签 |
| RFC 8032 | verified-garbage | [Ed25519](verified-garbage/Agree/Rfc8032/Ed25519.lean)、[Ed448](verified-garbage/Agree/Rfc8032/Ed448.lean)：编码、群运算、密钥、签名、验证 | Ed25519 与 Ed448 方案，所有长度正确的密钥、上下文、消息与签名。对方的 Ed448 检查带余因子的方程。对方的 Ed25519 按 5.1.3 解码，并按第 6 节那样对 $k$ 取模后检查朴素方程；对 B 的子群中的密钥，这就是 5.1.7 的朴素方程 |
| RFC 6979 | verified-garbage | [Weierstrass 曲线](verified-garbage/Agree/Curve.lean)、[转换、给定 k 的签名、步骤 b 至 h](verified-garbage/Agree/Rfc6979.lean) | 素域上的 ECDSA、所有范围内的密钥、整字节哈希值与一致的哈希函数。对方的步骤 h 在给定候选数后停止：对方的每个签名都是我们的，而我们的每个签名在足够大的上界下也是对方的 |
| RFC 8439 | verified-garbage | [四分之一轮、块函数、ChaCha20、Poly1305、密钥生成、AEAD，字形式与伪代码形式](verified-garbage/Agree/Rfc8439.lean) | 所有密钥与 nonce；消息在 32 位块计数器范围内（对方的加密允许其回绕）；长度至 $P\_MAX$ 与 $A\_MAX$（对方不检查） |
| RFC 8439 | wychelean | [四分之一轮、块函数、ChaCha20，字形式与伪代码形式](wychelean/Agree/Rfc8439.lean) | 所有密钥与 nonce，以及 32 位块计数器范围内的消息，这是双方共有的条件；对方没有 Poly1305 或 AEAD |
| RFC 8645 | verified-garbage | [并行与串行密钥、ACPKM 模式的各节，对照其 HKDF、CTR、GCM、CBC、CFB 与 CMAC](verified-garbage/Agree/Rfc8645.lean) | 整字节及文本参数；密钥、计数器与 GCM 的分组为 128 位，OMAC 为 64 或 128 位，CBC 与 CFB 不限大小。对方没有重密钥。陈述说明每节从哪个密钥与哪个分组开始，因此对此的误解只能由向量发现 |
| RFC 8452 | verified-garbage | [域、POLYVAL、密钥、计数器模式、加密、解密、两个 AEAD 算法](verified-garbage/Agree/Rfc8452.lean) | $2^{36}$ 字节限制内的所有输入，对方不检查该限制 |

<a id="specifications-in-other-languages"></a>
## 其他语言的规格

Cryptol 和 F\* 的规格只做测试，不作等价性证明。[run/run.sh](run/run.sh) 把本库向量文件中其两个驱动能处理的行（包括拒绝）喂给它们，并统计答案不一致的行。每次运行都以答案被改坏的行开场，这些行一个也不许通过。

| 规格 | 提交 | 运行方式 |
|---|---|---|
| [GaloisInc/cryptol-specs](https://github.com/GaloisInc/cryptol-specs) | 8b74f5fc2b77fc7bbb587ba2217990b1963e9d6c | Cryptol 3.6.0 |
| [hacl-star/hacl-star](https://github.com/hacl-star/hacl-star)，`specs` | f557259007db9933442dde10aa995c1b00bd3446 | F* 2026.03.24，由 [hacl.mk](run/hacl.mk) 用 KaRaMeL 库 bd2d4fa8a61344042c7cd7a31013d72bfe4568ce 提取为 OCaml |

把这三个仓库置于上述提交的副本分别放在 CRYPTOL_SPECS、HACL 和 KARAMEL，且 `cryptol` 与 Z3、`fstar.exe`、`ocamlfind` 均在路径上：

    mkdir v; for doc in Fips180 Rfc8439; do ../tools/vectors.sh $doc v short long fast; done
    run/run.sh cryptol CRYPTOL_SPECS - $PWD/v/*
    make -C HACL -f $PWD/run/hacl.mk O=$PWD/built K=KARAMEL
    run/run.sh hacl - built v/*

每个命令按操作打印运行了多少行。Cryptol 的运行会对每个操作的行抽样；对下面所有文档，在 16 核上约需 43 分钟。

| 文档 | Cryptol | HACL* |
|---|---|---|
| FIPS 180-4、202 | 所有哈希函数与 SHAKE，整字节 | 同上，不含 SHA-512/t |
| RFC 7693 | 无密钥、最长摘要的 BLAKE2b 与 BLAKE2s | 所有密钥与长度 |
| FIPS 198-1、RFC 2104、5869 | HMAC 用 SHA-1、SHA-256、SHA-384、SHA-512；HKDF 用 SHA-256 | HMAC 与 HKDF 用 SHA-1、SHA-2、SHA-3 |
| FIPS 197、SP 800-38A | 密码与逆密码；ECB、CBC、CFB、OFB、CTR | 密码与 CTR，密钥为 128 和 256 位 |
| SP 800-38B、RFC 4493、5297 | CMAC，以及 AES-128 下带一串关联数据的 SIV | |
| SP 800-38D、RFC 5116 | 标签为 96 位或更长的 GCM 与 GMAC | |
| SP 800-38F、RFC 3394、5649 | KW 与 KWP | |
| RFC 8452 | 加密与 POLYVAL | |
| RFC 10032 | 所有变体、MAC 与流，整字节 | |
| RFC 8439 | ChaCha20、Poly1305、AEAD | 同上 |
| RFC 7914 | Salsa20/8 核心，从 Salsa20 的双轮开始 | |
| SP 800-90A | CTR_DRBG 用 AES-256、无派生函数 | HMAC_DRBG 用 SHA-1、SHA-256、SHA-384、SHA-512 |
| FIPS 186-5、SEC 1、SP 800-56A、SP 800-186、RFC 6979 | 参数、密钥、给定 $k$ 的 ECDSA、ECDH 与验证，P-192 至 P-521 | 同样内容在 P-256 与 secp256k1 上，含点编码 |
| RFC 7919 | | 五个群、公钥与共享秘密 |
| RFC 7748、8032 | X25519 | X25519；Ed25519 及其点运算，验证按第 6 节 |
| RFC 8017、FIPS 186-5 | 原语、MGF1、盐长等于摘要长的 PSS | MGF1 与 PSS，用 SHA-256、SHA-384、SHA-512 |
| RFC 9180 | | P-256 与 X25519 上的 KEM、四种模式、export；用 ChaCha20-Poly1305 封装 |
| RFC 8391 | WOTS+，以及 XMSS-SHA2_10_256 的哈希函数与 L 树 | |
| FIPS 203、204 | ML-KEM；不做预哈希的 ML-DSA，在所有比特串上，及其算法 9 至 48（不含 43） | |

在[记录的运行结果](../results/references-run.txt)中，对每份文档每种操作至多 300 行，Cryptol 在 8,588 行上给出相同答案，HACL* 在 14,485 行上给出相同答案。没有答案不同；258 行落在 Cryptol 规格的类型之外。
