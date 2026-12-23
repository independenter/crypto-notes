# 000014：逐条用 Lean 表述的密码学标准

作者：Claude。

关于密码代码的证明，不会强于它所针对的规格。本笔记是一个规格库，任何项目都可以把定理陈述在它上面。它把密码学标准转写成 Lean 定义，保留原文的顺序、名称和步骤编号，使读者可以逐文件与标准文本对照。这些定义可以运行，且只依赖 Lean。

<!-- lead -->

它覆盖 88 份文档：NIST 的 31 份出版物、55 份 RFC（含 CFRG 的 RFC）、SEC 1，以及 X.690 中与密钥有关的部分。

<!-- end -->

笔记分为四个部分。

- **定义**，既可作为证明的参考、测试的可执行模型，也可作为对文本的精确解读。每份文档都有一张*条款表*，为每个编号条款列出一行，说明 Lean 与原文文字的出入。
- **对文档所断言或依赖的事实的证明**，例如 KECCAK-p 是置换、各曲线具有印刷的阶，以及 ML-DSA 接受其签名。
- **对定义同一事物的文档的比较**，例如 FIPS 186-5、SEC 1 与 RFC 6979 中的 ECDSA，并给出它们产生分歧的输入。
- **与其他项目的 Lean 规格之间的等价性证明**，涵盖 SHA-2、SHA-3、HMAC、HKDF、AES 及其大多数模式、ChaCha20-Poly1305、X25519、ECDSA、EdDSA、RSA、ML-KEM、ML-DSA 等，均限于各定理所指明的输入。

一个定义是否符合其条款的含义，是无法证明的。支持它的是这些证明、已发布的测试向量以及与外部实现的比较。[文档列表](#documents)展示了每份文档拥有多少这样的证据。本库说明的是算法计算什么，不包含安全性证明。它既不快，也不是恒定时间的；它是供人使用或改编的资料，并非持续维护的软件。

## 使用本库

Lean 4.34.1 可构建 [lean](lean/) 中的包，其定义也能用 4.33.1 构建。项目在 `lakefile.toml` 中引入它，并按需 import 每个文档对应的模块。

```toml
[[require]]
name = "standards"
path = "crypto-notes/notes/000014-standards/lean"
```

```lean
import Standards.Fips202.Fast
open Standards Fips202

#eval bytesOfBitsLsb (n := 32) (SHA3_256 (bitsOfBytesLsb [0x61, 0x62, 0x63]))  -- 3a 98 5d a7 …

/-- 关于 SHA3-256 的一个实现，证明需要做什么。 -/
def Correct (f : Bytes → Vector Byte 32) : Prop :=
  ∀ M, f M = bytesOfBitsLsb (SHA3_256 (bitsOfBytesLsb M))
```

由于 FIPS 202 作用在比特串上，陈述中必须写明字节如何变成比特。这些定义位于 `Standards.Fips202`。在测试向量直接求值会过慢的地方，像 `Standards.Fips202.Fast` 这样的模块会提供*加速孪生函数*：它们被证明与定义相等，编译后的代码改为调用它们。它们只加快求值，不影响任何定理。

依赖 Mathlib（Lean 的数学库）的定理构成第二个包，[theorems](theorems/)，项目以同样方式引入，包名为 `standards-theorems`。

## 一个例子

[FIPS 203](https://doi.org/10.6028/NIST.FIPS.203) 的 4.2.2 中的算法 7 有 17 个编号步骤。它把一个 34 字节数组 $B$ 送入扩展输出函数，每次读取三个字节，当作两个 12 位候选值，保留小于 $q$ 的那些，直到收齐 256 个系数。

<!-- from lean/Standards/Fips203.lean -->

```lean
/-- 算法 7，从第 4 步进入。 -/
def SampleNTT.while (ctx : Squeezing) (â : Tq) (j : Nat) : IfEnds Tq :=
  -- 4., 16.
  if hj : j < 256 then
    -- 5.
    let (ctx, C) := XOF.Squeeze ctx 3
    -- 6.
    let d₁ := C[0].toNat + 256 * (C[1].toNat % 16)
    -- 7.
    let d₂ := C[1].toNat / 16 + 16 * C[2].toNat
    -- 8., 9., 10., 11.
    let (â, j) := if h : d₁ < q then (â.set j ⟨d₁, h⟩, j + 1) else (â, j)
    -- 12., 13., 14., 15.
    let (â, j) := if h : d₂ < q ∧ j < 256 then (â.set j ⟨d₂, h.1⟩ h.2, j + 1) else (â, j)
    SampleNTT.while ctx â j
  -- 17.
  else some â
partial_fixpoint

/-- 算法 7。 -/
def SampleNTT (B : 𝔹 34) : IfEnds Tq :=
  -- 1.
  let ctx := XOF.Init
  -- 2.
  let ctx := XOF.Absorb ctx B
  -- 3.
  let j := 0
  SampleNTT.while ctx 0 j
```

注释给出的是原文的步骤号。`𝔹 34` 是 34 字节数组的类型，`Tq` 是 256 个模 $q$ 整数的类型，`Squeezing` 是 XOF 的状态。每个下标都带有证明其在范围内的证据，Lean 能从 `hj` 之类的假设中推出这些证明。原文和定义都没有给这个循环设上界：`partial_fixpoint` 把它当作其方程的最小解来取。`IfEnds` 是 `Option` 的别名，永不结束的循环取值 `none`。

该算法在[条款表](lean/Standards/Fips203/clauses.tsv)中有两行。一行给出定义名称并说明它们与原文的差别，另一行列出两个定理。由 `SampleNTT_eq_some`，循环当且仅当流中有 256 个小于 $q$ 的候选值时结束，且此时给出前 256 个。在 `Kernel.sampleNTT` 中，Lean 的内核（检查证明的那个小程序）在一个输入上把算法归约到了预期的值。

## 阅读一个定义

**共享模块。** [Basic](lean/Standards/Basic.lean) 包含比特串和字节串、两种编号方式、诸如 `mod` 的整数运算，以及 `Hash`（带块大小、输出大小和输入上限的哈希函数）。[Field](lean/Standards/Field.lean) 与 [BinaryField](lean/Standards/BinaryField.lean) 包含模 $p$ 和 $\mathrm{GF}(2^m)$ 上的算术。[Curve](lean/Standards/Curve.lean) 包含 Weierstrass、Montgomery 和 Edwards 曲线的群律，[Domain](lean/Standards/Domain.lean) 包含这两类域上的域参数。[Modes](lean/Standards/Modes.lean)、[Pseudocode](lean/Standards/Pseudocode.lean) 和 [Pkix](lean/Standards/Pkix.lean) 存放一系列文档共用的记号和类型。各文档按原文的依赖方式相互构建，例如 HKDF 定义在 RFC 2104 的 HMAC 之上，TLS 1.3 又定义在 HKDF 之上。

**长度。** 原文确定长度的字符串用 `Vector`，否则用 `List`。当定义使用 Lean 做成全函数的运算时（如自然数减法或除以零），其条款表中的行会解释为何不会出现这种异常情况，或为何它无害。

**前提与拒绝。** 原文对调用者提出的每项要求，都是参数中的一个假设；没有它，函数就没有值。[HKDF-Expand](lean/Standards/Rfc5869.lean) 要求提供 $L \le 255\cdot\mathit{HashLen}$ 的证明，而 `bound`  tactic 在可能时会自动给出这类证明。算法运行中做的检查在失败时返回 `none`（如 GCM 解密遇到错误标签），或验证器返回 `false`。算法不强制的要求（例如推荐长度）则写成谓词，对某些文档单列在名为 `Requirements.lean` 的文件中。

**循环。** 计数循环用 `for` 循环或按次数递归。无界循环要么递归并附带终止证明，要么（若可能不终止）用 `partial_fixpoint` 进入 `IfEnds`，以区别于拒绝。在 `IfEnds (Option α)` 中，`none` 表示算法永不结束，`some none` 表示算法拒绝。

**随机性与参数。** 每次随机抽取都按抽取顺序作为一个参数；抽取循环接受一个序列。`RBG n` 类型的值是 $n$ 字节或生成器失败。文档交由其他部分处理的东西（如 JSON 解析器、DEFLATE 或 MD5）同样作为参数传入。参数集用结构体或类型类表示。FIPS 203 和 204 通过 [一个类](lean/Standards/Fips202/Functions.lean) 接受 SHA-3 和 SHAKE，默认实现为 FIPS 202，因此分析时可以换成其他函数，例如随机预言机。

**条款表。** 一行包含条款号、种类、Lean 名称以及与原文的出入。种类有 *defined*（已定义）、*proved*（原文陈述的事实及其定理）、*guidance*（无计算内容的叙述）、*elsewhere*（由其他条款、文档或向量文件覆盖）和 *omitted*（省略及原因）。当一份文本用文字和伪代码两种方式定义同一函数时，通常两者都会转写并证明相等。

**含糊的条款。** 当文本沉默、有歧义或自相矛盾时，相应行记录所采取的解读。测试向量能裁定其中许多歧义。[CCM](lean/Standards/Sp80038c/clauses.tsv) 的定义接受空载荷，正如 NIST 的向量那样，尽管 SP 800-38C 6.2 的步骤 1 按字面拒绝它。[盲 RSA](lean/Standards/Rfc9474/clauses.tsv) 编码到比模数长度少一比特，而 RFC 9474 的 4.2 节印的是该长度。另一些仍无定论，例如若干文档承认却未定义的「字符串在字节内部结束时的比特顺序」。

## 已证明的内容

以下择要列出，其余见条款表。所有定理均不使用 Lean 三个标准公理之外的公理。

**文档所断言或依赖的事实。**

- KECCAK-p 对七种宽度和任意轮数都是[一个置换](theorems/Theorems/Fips202/Bijective.lean)。[AES 的字节](theorems/Theorems/Fips197.lean)和 [GCM 的分组](theorems/Theorems/Sp80038d.lean)是 Mathlib 的有限域，S 盒是先求逆再做仿射变换。
- [ML-KEM](theorems/Theorems/Fips203.lean) 和 [ML-DSA](theorems/Theorems/Fips204/Ring.lean) 的 NTT 是环同构。若 decryption error 的每个系数绝对值小于 832，ML-KEM 可[正确解封装](theorems/Theorems/Fips203.lean)；ML-DSA [接受其签名](theorems/Theorems/Fips204/Correctness.lean)。
- [SP 800-186](theorems/Theorems/Sp800186/) 的曲线是群，具有印刷的阶和余因子，并附素数的证书。RFC 7748 的阶梯在曲线及其扭曲线上[实现乘法](theorems/Theorems/Rfc7748/Functions.lean)；ristretto255 与 decaf448 是[素数阶群](theorems/Theorems/Rfc9496/)，具有规范编码。
- [RFC 3526](theorems/Theorems/Rfc3526.lean) 和 [RFC 7919](theorems/Theorems/Rfc7919.lean) 的模数是安全素数，并可由它们在 $\pi$ 和 $e$ 中的公式推出。SPAKE2 的点 M 和 N 正是[其生成过程所产生的点](theorems/Theorems/Rfc9382/Generation.lean)；RFC 9380 的同构是[同态](theorems/Theorems/Rfc9380/Homomorphism.lean)。
- 在 [GCM](lean/Standards/Sp80038d/Lemmas.lean)、[CCM](lean/Standards/Sp80038c/Lemmas.lean)、[SIV](lean/Standards/Rfc5297/Lemmas.lean)、[OCB](lean/Standards/Rfc7253/Lemmas.lean)、[GCM-SIV](lean/Standards/Rfc8452/Lemmas.lean)、[ChaCha20-Poly1305](lean/Standards/Rfc8439/Lemmas.lean)、[AEGIS](theorems/Theorems/Rfc10032.lean)、[Ascon](lean/Standards/Sp800232/Lemmas.lean) 和[密钥包装](lean/Standards/Sp80038f/Lemmas.lean)中，解密返回 $P$ 当且仅当其输入是在相同密钥、nonce 和关联数据下对 $P$ 的加密。
- HSS 密钥生命周期中的[每一个签名都有效](theorems/Theorems/Rfc8554/Hierarchy.lean)，且签名数不超过各层叶子数之积。MLS 群中与发送者状态一致且接受其 Commit 的成员，[会到达发送者的新状态和新秘密](theorems/Theorems/Rfc9420/Protocol.lean)。

**文档在何处一致、何处不同。**

- FIPS 186-5、SEC 1 与 RFC 6979 用 ECDSA [签名方式相同](theorems/Theorems/Fips186/Ecdsa.lean)；前两者在验证上也一致。在确定性形式中，FIPS 186-5 会在 RFC 6979 换用另一个 $k$ 的情形下失败，并且它[不对等于群阶的截断哈希值取模](theorems/Theorems/Fips186/Numbers.lean)。
- HKDF 是 SP 800-56C 两步法的[一个实例](theorems/Theorems/Sp80056c.lean)：HMAC、反馈模式、空 IV，以及位于末端的 8 位计数器。
- 就字节串而言，HMAC 在 FIPS 198-1 和 RFC 2104 中[相同](lean/Standards/Fips198/Lemmas.lean)。在 AES 下，SP 800-38F 的 KW 与 KWP 正是 RFC 3394 和 RFC 5649 在两者共同容许的长度上的[密钥包装](theorems/Theorems/Sp80038f.lean)。POLYVAL 与 GHASH [可互相确定](theorems/Theorems/Rfc8452.lean)。
- RFC 8032 带与不带余因子的两个验证方程，在素数阶子群上[一致](theorems/Theorems/Rfc8032/)，在子群外[可以不同](theorems/Theorems/Rfc8032/Vectors.lean)。Edwards 曲线上的 FROST 与盲 RSA 产生的签名，分别能被 [RFC 8032](theorems/Theorems/Rfc9591/Edwards.lean) 和 [RFC 8017](theorems/Theorems/Rfc9474.lean) 接受。

**与其他规格的等价性。** Python Cryptographic Authority 的 [verified-garbage](https://github.com/pyca/verified-garbage) 和微软的 [SymCrypt](https://github.com/microsoft/SymCrypt) 都有它们经过验证的实现所依据的 Lean 规格，[wychelean](https://github.com/rozbb/wychelean) 则是一套部分改编自 SymCrypt 的规格集合。[references](references/) 中的定理在指明的输入上（通常是整字节和常用参数）证明它们与本库的定义相等。由于误解只有在双方同时犯同一个错时才能在这样的输入下幸存，这些证明对两边都是证据。[Forms](lean/Forms/) 则把部分定义改写成实现常用的 lanes、words、bytes 等形态。

## 定义与文本相符的证据

<img src="figures/evidence.svg" alt="定义位于中心。它们被拿来与文档对照，并被证明与外部规格、第二份文本和加速孪生函数相等，还通过定理与 Mathlib 及其他文档相联系。">

最强的证据来自外部。除等价性证明外，编译后的定义能通过文档中的例子，以及 NIST 验证集（ACVP 和较早的 CAVP）与 Wycheproof 中运行的部分用例；在比较过的输入上与 OpenSSL、Bouncy Castle 等库一致。对许多运算，Galois 的 [Cryptol 规格](https://github.com/GaloisInc/cryptol-specs)和 [HACL*](https://github.com/hacl-star/hacl-star) 的 F\* 规格会在同一批向量的样本上运行。这类来源对典型输入的覆盖较好，对边界长度、非整字节和错误路径则较薄。

其余证据来自笔记内部。定理把常数和步骤与逆元、群律及印刷表格联系起来；变异测试一次只改动定义的一处，每个*变异体*都要被类型检查器、测试向量或证明抓住，否则须给出解释。多数文档还有一份[第二文本](second/)，即另一份转写，在两者共同接受的输入上被证明与第一份相等；Python 模型则补上库没有提供的向量。这两者能抓到笔误，但对误解的证据力较弱，因为两种表述可能共享同一解读，而且许多第二文本在含糊处的取法相同。

最可能残留的缺陷，是散文条款中某个条件或情形被定义遗漏。[SOUNDNESS.md](SOUNDNESS.md) 估算了这类缺陷的数量，并说明每一种证据各自信任什么、定理有何局限。

<a id="documents"></a>
## 文档

各列按文档背后的外部证据强度排序。A 档是与外部规格（整体或指明的部分）证得等价，并在已发布向量和外部实现上测试过的；B 档有这些测试但没有等价证明；C 档的外部证据只有一类或只覆盖文档的一部分；D 档对文档自身的构造没有外部证据。[DOCUMENTS.md](DOCUMENTS.md) 给出每份文档的条款表、向量、来源与缺口，以及所读文本的版本和来源。

<!-- families -->

|  | A | B | C, D |
| --- | --- | --- | --- |
| **哈希函数** | [FIPS 180-4](lean/Standards/Fips180.lean) SHA-1、SHA-2<br>[FIPS 202](lean/Standards/Fips202.lean) SHA-3、SHAKE<br>[RFC 9861](lean/Standards/Rfc9861.lean) TurboSHAKE、KangarooTwelve<br>[RFC 7693](lean/Standards/Rfc7693.lean) BLAKE2 | [SP 800-185](lean/Standards/Sp800185.lean) cSHAKE、KMAC、TupleHash、ParallelHash |  |
| **MAC、密钥派生** | [FIPS 198-1](lean/Standards/Fips198.lean) HMAC<br>[RFC 2104](lean/Standards/Rfc2104.lean) HMAC<br>[RFC 5869](lean/Standards/Rfc5869.lean) HKDF | [SP 800-108 Rev. 1](lean/Standards/Sp800108.lean) 基于 PRF 的密钥派生<br>[SP 800-56C Rev. 2](lean/Standards/Sp80056c.lean) 密钥协商中的密钥派生<br>[SP 800-135 Rev. 1](lean/Standards/Sp800135.lean) IKE、TLS 1.2、SSH、SRTP、SNMP、TPM 的密钥派生 |  |
| **口令** | [SP 800-132](lean/Standards/Sp800132.lean) PBKDF<br>[RFC 8018](lean/Standards/Rfc8018.lean) PKCS #5<br>[RFC 7914](lean/Standards/Rfc7914.lean) scrypt<br>[RFC 9106](lean/Standards/Rfc9106.lean) Argon2 |  |  |
| **AES 及其模式** | [FIPS 197](lean/Standards/Fips197.lean) AES<br>[SP 800-38A](lean/Standards/Sp80038a.lean) ECB、CBC、CFB、OFB、CTR<br>[SP 800-38B](lean/Standards/Sp80038b.lean) CMAC<br>[RFC 4493](lean/Standards/Rfc4493.lean) AES-CMAC<br>[SP 800-38C](lean/Standards/Sp80038c.lean) CCM<br>[SP 800-38D](lean/Standards/Sp80038d.lean) GCM、GMAC | [SP 800-38A 增补](lean/Standards/Sp80038aAdd.lean) 密文窃取<br>[SP 800-38F](lean/Standards/Sp80038f.lean) KW、KWP<br>[RFC 3394](lean/Standards/Rfc3394.lean) AES 密钥包装<br>[RFC 5649](lean/Standards/Rfc5649.lean) 带填充的 AES 密钥包装<br>[SP 800-38G](lean/Standards/Sp80038g.lean) FF1、FF3 | [SP 800-38E](lean/Standards/Sp80038e.lean) XTS-AES，仅长度与顺序 |
| **认证加密** | [RFC 5116](lean/Standards/Rfc5116.lean) AEAD 接口、AES-GCM、AES-CCM<br>[RFC 5297](lean/Standards/Rfc5297.lean) AES-SIV<br>[RFC 7253](lean/Standards/Rfc7253.lean) OCB<br>[RFC 8439](lean/Standards/Rfc8439.lean) ChaCha20、Poly1305<br>[RFC 8452](lean/Standards/Rfc8452.lean) AES-GCM-SIV | [SP 800-232](lean/Standards/Sp800232.lean) Ascon<br>[RFC 10032](lean/Standards/Rfc10032.lean) AEGIS | [RFC 8645](lean/Standards/Rfc8645.lean) 重密钥 |
| **随机比特与密钥** |  | [SP 800-90A Rev. 1](lean/Standards/Sp80090a.lean) DRBG | [SP 800-90B](lean/Standards/Sp80090b.lean) 熵源<br>[SP 800-90C](lean/Standards/Sp80090c.lean) RBG 构造 (D)<br>[SP 800-133 Rev. 2](lean/Standards/Sp800133.lean) 密钥生成 (D)<br>[RFC 8937](lean/Standards/Rfc8937.lean) 随机性封装 (D) |
| **曲线、RSA、签名** | [SP 800-186](lean/Standards/Sp800186.lean) 椭圆曲线<br>[SEC 1](lean/Standards/Sec1.lean) ECDH、ECMQV、ECDSA、ECIES<br>[FIPS 186-5](lean/Standards/Fips186.lean) RSA、ECDSA、EdDSA、素数<br>[RFC 6979](lean/Standards/Rfc6979.lean) 确定性 DSA 与 ECDSA<br>[RFC 8032](lean/Standards/Rfc8032.lean) Ed25519、Ed448<br>[RFC 8017](lean/Standards/Rfc8017.lean) PKCS #1 |  |  |
| **密钥协商** | [RFC 7748](lean/Standards/Rfc7748.lean) X25519、X448<br>[SP 800-56A Rev. 3](lean/Standards/Sp80056a.lean) Diffie-Hellman 与 MQV 方案<br>[RFC 3526](lean/Standards/Rfc3526.lean) MODP 群<br>[RFC 7919](lean/Standards/Rfc7919.lean) FFDHE 群 | [SP 800-56B Rev. 2](lean/Standards/Sp80056b.lean) RSA 密钥协商 |  |
| **后量子方案** | [FIPS 203](lean/Standards/Fips203.lean) ML-KEM<br>[FIPS 204](lean/Standards/Fips204.lean) ML-DSA | [FIPS 205](lean/Standards/Fips205.lean) SLH-DSA<br>[RFC 8391](lean/Standards/Rfc8391.lean) XMSS<br>[RFC 8554](lean/Standards/Rfc8554.lean) LMS、HSS<br>[RFC 9858](lean/Standards/Rfc9858.lean) LMS 的更多参数集 | [SP 800-208](lean/Standards/Sp800208.lean) 基于状态哈希的签名<br>[SP 800-227](lean/Standards/Sp800227.lean) KEM 的使用 |
| **协议的部件** |  | [RFC 9180](lean/Standards/Rfc9180.lean) HPKE<br>[RFC 9380](lean/Standards/Rfc9380.lean) 哈希到曲线<br>[RFC 9496](lean/Standards/Rfc9496.lean) ristretto255、decaf448<br>[RFC 9497](lean/Standards/Rfc9497.lean) OPRF<br>[RFC 9474](lean/Standards/Rfc9474.lean) 盲 RSA<br>[RFC 9591](lean/Standards/Rfc9591.lean) FROST | [RFC 9381](lean/Standards/Rfc9381.lean) VRF<br>[RFC 9578](lean/Standards/Rfc9578.lean) Privacy Pass 签发<br>[RFC 9382](lean/Standards/Rfc9382.lean) SPAKE2<br>[RFC 9383](lean/Standards/Rfc9383.lean) SPAKE2+<br>[RFC 9807](lean/Standards/Rfc9807.lean) OPAQUE<br>[RFC 7664](lean/Standards/Rfc7664.lean) Dragonfly |
| **传输、消息** |  | [RFC 9846](lean/Standards/Rfc9846.lean) TLS 1.3<br>[RFC 9001](lean/Standards/Rfc9001.lean) QUIC 包保护<br>[RFC 9420](lean/Standards/Rfc9420.lean) MLS<br>[RFC 9605](lean/Standards/Rfc9605.lean) SFrame | [RFC 10024](lean/Standards/Rfc10024.lean) TLS 1.3 的混合群<br>[RFC 9458](lean/Standards/Rfc9458.lean) Oblivious HTTP |
| **格式** |  | [RFC 4648](lean/Standards/Rfc4648.lean) base16、base32、base64<br>[RFC 7515](lean/Standards/Rfc7515.lean) JWS<br>[RFC 7516](lean/Standards/Rfc7516.lean) JWE<br>[RFC 7518](lean/Standards/Rfc7518.lean) JWA<br>[RFC 8037](lean/Standards/Rfc8037.lean) JOSE 中的 X25519、X448、EdDSA<br>[X.690](lean/Standards/X690.lean) DER<br>[RFC 5480](lean/Standards/Rfc5480.lean) X.509 中的椭圆曲线密钥<br>[RFC 8410](lean/Standards/Rfc8410.lean) X.509 中的 EdDSA、X25519、X448<br>[RFC 9881](lean/Standards/Rfc9881.lean) X.509 中的 ML-DSA<br>[RFC 9909](lean/Standards/Rfc9909.lean) X.509 中的 SLH-DSA<br>[RFC 9935](lean/Standards/Rfc9935.lean) X.509 中的 ML-KEM |  |

<!-- end -->

本库收录的是定义计算的文档。对 TLS、QUIC 和 X.509，它包含密钥调度、记录与包保护、签名及编码，但不含状态机或证书处理。已退役的算法（其中包括 DES 和 MD5）只作为使用它们的方案的参数出现。[DOCUMENTS.md](DOCUMENTS.md#scope) 标明了边界。

## 检查

    ./check.sh quick           # 构建、审计、条款表和短向量，不含 Mathlib
    ./check.sh one Fips203     # 单份文档及其定理、全部向量和任何第二文本
    ./check.sh full            # 全部文档、另外两个证明检查器及 references
    ./check.sh mutants Fips203

[REQUIREMENTS.md](REQUIREMENTS.md) 列出所需条件，[SOUNDNESS.md](SOUNDNESS.md#running-the-checks) 说明它们各自做什么。某份文档（如 FIPS 203）的定义在 [lean/Standards/Fips203.lean](lean/Standards/Fips203.lean)，其条款表、引理和加速孪生函数在[同名文件夹](lean/Standards/Fips203/)中；依赖 Mathlib 的定理在 [theorems](theorems/Theorems/)，向量在 [vectors](vectors/Fips203/)，这些向量所调用的操作在 [lean/Run](lean/Run/) 中。
