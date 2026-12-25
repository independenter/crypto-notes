import Standards.Basic
import Gmt0004

/-!
# GM/T 0044-2016 SM9 标识密码算法：参考定义（学习工作区 · MVP）

对照原文：`D:\workspace\GM-Standards\output_gmt\GMT 0044.{1,2,3,4,5}-2016` 与
第5部分 PDF 文本层。数值约定全部以 `ref/NOTES.md`（锁定的约定表）与
`ref/anchors.json`（第5部分附录 A/D 锚点）为准；Python 参考实现
`ref/sm9_ref.py`（31/33 PASS）先行验证后才落 Lean。

本文件覆盖（转写范围与 omitted 见 `Gmt0044/clauses.tsv`）：
- 第5部分 §1/§2：参数 T/TR/Q/b=5/N/P1/P2（P2 的 Fq2 分量序 = (高维 u 系数, 常数)）；
- 0044.1 §3.2 域塔：Fq2 = Fq[u]/(u²+2)、Fq4 = Fq2[v]/(v²−u)、Fq12 = Fq[w]/(w¹²+2)
  （扁平表示，u=w⁶、v=w³；分量「高维在前」的序列化序对应扁平次数
  [11,5,8,2,10,4,7,1,9,3,6,0]）；
- 0044.1 §4.3 / §4.5：E(Fq) 与扭曲线 E'(Fq2): y² = x³ + 5u 的点加/倍点/标量乘
  （无穷远记 none，即 Python 实现的 None）；
- 0044.2 §5.4.2（0044.4 §5.4.2 同构）：H1/H2 密码杂凑辅助函数——前缀 0x01/0x02、
  ct 4 字节大端自 1 起、hlen = 320 比特（两次 SM3 拼接取最左 320 位）、(Ha mod (n−1))+1；
  复用 Gmt0004.sm3；
- 0044.2 §7.1 B5–B6 中不依赖配对的部分：h1 = H1(IDA∥hid)、P = [h1]P2 + Ppub-s。

## departure（如实声明）

**配对 e()（0044.1 附录 B）未转写**：第5部分示例印刷的 g/w/t/u 在本工作区
Python 参考实现的全部合法配对构造下均未复现（排查记录见 ref/NOTES.md §三.1：
B.6.2 省略 Miller 分母的伪代码在 SM9 塔上不合法——u 在 Fq2 中既非平方亦非立方）。
本工作区不转写配对，签名/加密中依赖配对的步骤随之 omitted。

实现风格：全部 Nat + mod（学习工作区正确第一，不追求性能，无 @[csimp] 孪生）。
-/

namespace Gmt0044

open Standards

/-- Fq2 = Fq[u]/(u²+2) 的元素表示：(高维 u 系数, 常数)（第5部分 §2；详见 §3.2 节）。 -/
abbrev Fq2 := Nat × Nat

/-! ## GM/T 0044.5 §1：系统参数 -/

/-- 特征多项式参数 t（第5部分 §1）。 -/
def T : Nat := 0x600000000058F98A

/-- 群阶的迹 tr(t) = 6t² + 1（第5部分 §1）。 -/
def TR : Nat := 0xD8000000019062ED0000B98B0CB27659

/-- 基域特征 q = q(t)（第5部分 §1）。 -/
def Q : Nat := 0xB640000002A3A6F1D603AB4FF58EC74521F2934B1A7AEEDBE56F9B27E351457D

/-- E(Fq): y² = x³ + b 的 b = 5（第5部分 §1）。 -/
def B : Nat := 5

/-- 群阶 N = q + 1 − tr（第5部分 §1）。 -/
def N : Nat := 0xB640000002A3A6F1D603AB4FF58EC74449F2934B18EA8BEEE56EE19CD69ECF25

/-- G1 生成元 P1 ∈ E(Fq)（第5部分 §2，x‖y 各 32 字节大端）。 -/
def P1 : Nat × Nat :=
  (0x93DE051D62BF718FF5ED0704487D01D6E1E4086909DC3280E8C4E4817C66DDDD,
   0x21FE8DDA4F21E607631065125C395BBC1C1C00CBFA6024350C464CD70A3EA616)

/-- G2 生成元 P2 ∈ E'(Fq2)（第5部分 §2；x‖y 各为 64 字节 Fq2，高维在前，
    元素 = (高维 u 系数, 常数)，锁定依据见 ref/NOTES.md §二）。 -/
def P2 : Fq2 × Fq2 :=
  ((0x85AEF3D078640C98597B6027B441A01FF1DD2C190F5E93C454806C11D8806141,
    0x3722755292130B08D2AAB97FD34EC120EE265948D19C17ABF9B7213BAF82D65B),
   (0x17509B092E845C1266BA0D262CBEE6ED0736A96FA347C8BD856DC76B84EBEB96,
    0xA7CF28D519BE3DA65F3170153D278FF247EFBA98A71A08116215BBA5C999A7C7))

/-- 嵌入次数 k = 12（第5部分 §1）。 -/
def KEMB : Nat := 12

/-! ## GM/T 0044.1 §3.2：Fq2 = Fq[u]/(u²+2)

元素 = (高维 u 系数, 常数)，即 a = a₁·u + a₀（第5部分 §2：序列化高维在前）。
约定锁定依据见 ref/NOTES.md：P2 坐标在该分量序下精确满足 y² − x³ = 5u，
且 [ks]P2 = Ppub-s 等附录锚点全部命中。 -/

/-- 截断减法保护：a − b mod Q。 -/
def subMod (a b : Nat) : Nat := (a % Q + Q - b % Q) % Q

/-- Fq2 加。 -/
def f2Add (x y : Fq2) : Fq2 := ((x.1 + y.1) % Q, (x.2 + y.2) % Q)

/-- Fq2 减。 -/
def f2Sub (x y : Fq2) : Fq2 := (subMod x.1 y.1, subMod x.2 y.2)

/-- Fq2 负。 -/
def f2Neg (x : Fq2) : Fq2 := ((Q - x.1 % Q) % Q, (Q - x.2 % Q) % Q)

/-- Fq2 数乘。 -/
def f2Scale (x : Fq2) (c : Nat) : Fq2 := (x.1 * c % Q, x.2 * c % Q)

/-- Fq2 乘：u² = −2。(a₁u+a₀)(b₁u+b₀) = (a₁b₀+a₀b₁)u + (a₀b₀ − 2a₁b₁)。 -/
def f2Mul (x y : Fq2) : Fq2 :=
  ((x.1 * y.2 + x.2 * y.1) % Q,
   subMod (x.2 * y.2) (2 * (x.1 * y.1)))

/-- u 在 Fq2 中的像 (1, 0)（塔基准元素）。 -/
def f2U : Fq2 := (1, 0)

/-- 模幂（平方-乘，全程 % m；模逆 x^(m−2) 的底层，0044.1 附录 C.1.2 的费马实现）。
    注意 e = e'+1：当前位是 e 的最低位，故奇偶看 e' % 2 = 0、折半用 (e'+1)/2
    （初版写成 e'%2=1 与 e'/2，整条链全错，见学习日志）。 -/
def modPowAux (m b : Nat) (e : Nat) (acc : Nat) : Nat :=
  match e with
  | 0 => acc
  | e' + 1 =>
    let acc' := if e' % 2 = 0 then (acc * b) % m else acc
    modPowAux m ((b * b) % m) ((e' + 1) / 2) acc'
  termination_by e

def modPow (b e m : Nat) : Nat :=
  if m = 0 then 0 else modPowAux m (b % m) e 1

/-- Fq 模逆（0044.1 附录 C.1.2：x^(q−2)，费马小定理）。 -/
def fqInv (x : Nat) : Nat := modPow x (Q - 2) Q

/-- Fq2 模逆（0044.1 附录 C.1.2）：范数 N(x) = a₀² + 2a₁²，
    x⁻¹ = (−a₁·N⁻¹, a₀·N⁻¹)。 -/
def f2Inv (x : Fq2) : Fq2 :=
  let d := fqInv ((x.2 * x.2 + 2 * (x.1 * x.1)) % Q)
  ((Q - x.1 * d % Q) % Q, x.2 * d % Q)

/-- Fq2 幂（位序修正见 modPowAux 注）。 -/
def f2Pow (x : Fq2) (e : Nat) : Fq2 :=
  match e with
  | 0 => (0, 1)
  | e' + 1 =>
    let r := f2Pow x ((e' + 1) / 2)
    let s := f2Mul r r
    if e' % 2 = 0 then f2Mul s x else s
  termination_by e

/-! ## GM/T 0044.1 §3.2：Fq4 = Fq2[v]/(v²−u)

塔约定锁定依据：w¹² + 2 在 Fq 上不可约（x^(q^12) ≡ x 且与 x^(q^m)−x,
m=1,2,3,4,6 互素，见 ref/NOTES.md）。Fq4 = a₁·v + a₀，元素 = (v 系数, 常数)。 -/

abbrev Fq4 := Fq2 × Fq2

def f4Add (x y : Fq4) : Fq4 := (f2Add x.1 y.1, f2Add x.2 y.2)
def f4Sub (x y : Fq4) : Fq4 := (f2Sub x.1 y.1, f2Sub x.2 y.2)

/-- Fq4 乘：(a₁v+a₀)(b₁v+b₀) = (a₁b₁)v² + (a₁b₀+a₀b₁)v + a₀b₀，v² = u。 -/
def f4Mul (x y : Fq4) : Fq4 :=
  (f2Add (f2Mul x.2 y.2) (f2Mul f2U (f2Mul x.1 y.1)),
   f2Add (f2Mul x.1 y.2) (f2Mul x.2 y.1))

/-- Fq4 逆（共轭范数：(a₀+a₁v)(a₀−a₁v) = a₀² − a₁²v² = a₀² + 2a₁²，Fq2 常数）。 -/
def f4Inv (x : Fq4) : Fq4 :=
  let n : Fq2 := f2Add (f2Mul x.2 x.2) (f2Mul (f2Mul f2U f2U) (f2Mul x.1 x.1))
  let d := fqInv n.2   -- n 为 Fq2 常数（v 系数为 0），n.2 即常数值
  (f2Scale (f2Neg x.1) d, f2Scale x.2 d)

/-! ## GM/T 0044.1 §3.2：Fq12 扁平表示 Fq[w]/(w¹²+2)

系数表 List Nat（下标 = w 的次数，定长 12），w¹² = −2；u = w⁶、v = w³。
12 分量「高维在前」序列化对应扁平次数 [11,5,8,2,10,4,7,1,9,3,6,0]
（第5部分 §2；锁定依据：印刷 t/w/u 在该读法下是 μ_N 成员，ref/NOTES.md）。 -/

abbrev Fq12 := List Nat

/-- 定长 12、系数落 [0,Q) 的规范形。 -/
def f12Of (l : List Nat) : Fq12 :=
  ((l.map (· % Q)).take 12 ++ List.replicate 12 0).take 12

/-- Fq12 加。 -/
def f12Add (a b : Fq12) : Fq12 :=
  (List.range 12).map fun i => (a.getD i 0 + b.getD i 0) % Q

/-- Fq12 减。 -/
def f12Sub (a b : Fq12) : Fq12 :=
  (List.range 12).map fun i => subMod (a.getD i 0) (b.getD i 0)

/-- acc[i+off] += src[i]（mod Q）。 -/
def polyAddAt (acc : List Nat) (off : Nat) (src : List Nat) : List Nat :=
  (List.range acc.length).map fun i =>
    if off ≤ i ∧ i - off < src.length then
      (acc.getD i 0 + src.getD (i - off) 0) % Q
    else acc.getD i 0

/-- 普通多项式卷积（长 len a + len b）。 -/
def f12Conv (a b : List Nat) : List Nat :=
  let n := a.length + b.length
  (List.range n).foldl (fun acc i =>
      polyAddAt acc i (b.map (· * a.getD i 0 % Q))) (List.replicate n 0)

/-- 2^e mod Q（w¹² = −2 折回用；奇数次幂的负号在 f12Coeff 里按奇偶处理，
    不能预先折成正剩余再减——那会双重取负）。 -/
def pow2Mod (e : Nat) : Nat :=
  (List.range e).foldl (fun acc _ => (acc * 2) % Q) 1

/-- 卷积结果按 w¹² = −2 折回：r[d] += (−2)^k·r[d+12k]。 -/
def f12Coeff (r : List Nat) (d : Nat) : Nat :=
  (List.range ((r.length - d + 11) / 12 + 1)).foldl (fun acc k =>
      let i := d + 12 * k
      if i < r.length then
        if k % 2 = 0 then (acc + pow2Mod k * r.getD i 0) % Q
        else subMod acc (pow2Mod k * r.getD i 0)
      else acc) 0

/-- Fq12 乘：卷积后按 w¹² = −2 折回。 -/
def f12Mul (a b : Fq12) : Fq12 :=
  (List.range 12).map (f12Coeff (f12Conv a b))

/-- 去尾部零（多项式规范形）。 -/
def polyTrim (l : List Nat) : List Nat :=
  l.reverse.dropWhile (· = 0) |>.reverse

/-- 带余除法（fuel 循环：每轮余式次数严格降）。返回（商的单项式表, 余式）。
    `b` 为除式（非零规范形），`ib` 为其最高项系数的逆。 -/
def f12DivModAux (fuel : Nat) (b : List Nat) (db : Nat) (ib : Nat)
    (_q : List Nat) (r : List Nat) : List (Nat × Nat) × List Nat :=
  match fuel with
  | 0 => ([], polyTrim r)
  | fuel' + 1 =>
    let rt := polyTrim r
    if rt.length ≤ db then ([], rt) else
      let c := (rt.getLast! * ib) % Q
      let shift := rt.length - db
      -- r −= c·w^shift·b
      let r' := (List.range rt.length).map fun i =>
        if shift ≤ i ∧ i - shift < b.length then
          subMod (rt.getD i 0) (c * b.getD (i - shift) 0)
        else rt.getD i 0
      let (qs, r'') := f12DivModAux fuel' b db ib [] (polyTrim r')
      ((shift, c) :: qs, r'')
  termination_by fuel

/-- Fq12 带余除法（商折回 12 长规范形，余式同）。 -/
def f12DivMod (a b : Fq12) : Fq12 × Fq12 :=
  let bt := polyTrim b
  let db := bt.length
  let ib := fqInv bt.getLast!
  let (qs, r) := f12DivModAux (polyTrim a).length b db ib (polyTrim a) []
  ((List.range 12).foldl (fun acc i =>
      acc.set i ((qs.filter (·.1 = i)).foldl (fun acc p => (acc + p.2) % Q) 0))
      (List.replicate 12 0),
   f12Of r)

/-- 模多项式 w¹² + 2（截断前的完整系数表：常数 2、次数 12 系数 1）。 -/
def f12Modulus : List Nat := [2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]

/-- Fq12 逆（0044.1 附录 C.1.2：对模多项式 w¹²+2 做扩展欧几里得）。
    不变量 sᵢ·a ≡ rᵢ (mod M)；不可约 ⇒ 终态 g 为非零常数。 -/
def f12InvAux (fuel : Nat) (r0 r1 s0 s1 : List Nat) : Fq12 × Fq12 :=
  match fuel with
  | 0 => ([0], [0])
  | fuel' + 1 =>
    if (polyTrim r1).isEmpty then (polyTrim r0, s0) else
      let (q, rem) := f12DivMod r0 r1
      f12InvAux fuel' (polyTrim r1) rem s1 (f12Sub s0 (f12Mul q s1))
  termination_by fuel

/-- Fq12 模逆入口。 -/
def f12Inv (a : Fq12) : Fq12 :=
  let (g, s) := f12InvAux 24 (polyTrim a) f12Modulus [1] []
  let ic := fqInv (g.getD 0 1)
  s.map (· * ic % Q)

/-- Fq12 幂（位序修正见 modPowAux 注）。 -/
def f12Pow (a : Fq12) (e : Nat) : Fq12 :=
  match e with
  | 0 => f12Of [1]
  | e' + 1 =>
    let r := f12Pow a ((e' + 1) / 2)
    let s := f12Mul r r
    if e' % 2 = 0 then f12Mul s a else s
  termination_by e

/-! ## GM/T 0044.1 §4.3（a=0）：E(Fq) 的点加 / 倍点 / 标量乘

无穷远点记 none（对应 Python 参考实现的 None）。公式为 §4.3 d)/e) 的
仿射弦-切线法则：λ = (y₂−y₁)/(x₂−x₁) 或 λ = 3x²/2y，逆用费马模逆。 -/

abbrev G1Pt := Option (Nat × Nat)

/-- E(Fq) 倍点（0044.1 §4.3 e)；y = 0 时 2P = O）。 -/
def g1Dbl : G1Pt → G1Pt
  | none => none
  | some (x, y) =>
    if y % Q = 0 then none else
      let lam := (3 * x * x % Q) * fqInv ((2 * y) % Q) % Q
      let x3 := (lam * lam + Q * Q - 2 * (x % Q)) % Q
      some (x3, subMod (lam * subMod x x3) y)

/-- E(Fq) 点加（0044.1 §4.3 d)）：x₁ = x₂ 且 y₁ = −y₂ 时 P + Q = O；
    x₁ = x₂ 其余情形归结为倍点。 -/
def g1Add : G1Pt → G1Pt → G1Pt
  | none, q => q
  | p, none => p
  | some (x1, y1), some (x2, y2) =>
    if x1 % Q = x2 % Q then
      if (y1 + y2) % Q = 0 then none
      else g1Dbl (some (x1, y1))
    else
      let lam := subMod y2 y1 * fqInv (subMod x2 x1) % Q
      let x3 := (lam * lam + Q * Q - x1 % Q + Q * Q - x2 % Q) % Q
      some (x3, subMod (lam * subMod x1 x3) y1)

/-- E(Fq) 标量乘（0044.1 附录 A.2 算法一：平方-乘；位序修正见 modPowAux 注）。 -/
def g1MulAux (pt : G1Pt) (e : Nat) (acc : G1Pt) : G1Pt :=
  match e with
  | 0 => acc
  | e' + 1 =>
    let acc' := if e' % 2 = 0 then g1Add acc pt else acc
    g1MulAux (g1Dbl pt) ((e' + 1) / 2) acc'
  termination_by e

/-- E(Fq) 标量乘入口。 -/
def g1Mul (pt : G1Pt) (k : Nat) : G1Pt := g1MulAux pt k none

/-! ## GM/T 0044.1 §4.5：扭曲线 E'(Fq2): y² = x³ + 5u（第5部分 §1）

β = u = √−2，即 b' = 5u = (5, 0)（分量序见上；锁定依据：P2 反推
y² − x³ = 5u 精确成立，[N]P2 = O）。 -/

/-- 扭曲线参数 5u。 -/
def B2 : Fq2 := (5, 0)

abbrev G2Pt := Option (Fq2 × Fq2)

/-- E'(Fq2) 倍点（0044.1 §4.3 e) 在 Fq2 上）。 -/
def g2Dbl : G2Pt → G2Pt
  | none => none
  | some (x, y) =>
    if y == (0, 0) then none else
      let lam := f2Mul (f2Mul (0, 3) (f2Mul x x)) (f2Inv (f2Add y y))  -- (0,3) 即常数 3（分量序：高维在前）
      let x3 := f2Sub (f2Mul lam lam) (f2Add x x)
      some (x3, f2Sub (f2Mul lam (f2Sub x x3)) y)

/-- E'(Fq2) 点加（0044.1 §4.3 d) 在 Fq2 上）。 -/
def g2Add : G2Pt → G2Pt → G2Pt
  | none, q => q
  | p, none => p
  | some (x1, y1), some (x2, y2) =>
    if x1 == x2 then
      if f2Add y1 y2 == (0, 0) then none
      else g2Dbl (some (x1, y1))
    else
      let lam := f2Mul (f2Sub y2 y1) (f2Inv (f2Sub x2 x1))
      let x3 := f2Sub (f2Sub (f2Mul lam lam) x1) x2
      some (x3, f2Sub (f2Mul lam (f2Sub x1 x3)) y1)

/-- E'(Fq2) 标量乘（0044.1 附录 A.2 算法一；位序修正见 modPowAux 注）。 -/
def g2MulAux (pt : G2Pt) (e : Nat) (acc : G2Pt) : G2Pt :=
  match e with
  | 0 => acc
  | e' + 1 =>
    let acc' := if e' % 2 = 0 then g2Add acc pt else acc
    g2MulAux (g2Dbl pt) ((e' + 1) / 2) acc'
  termination_by e

/-- E'(Fq2) 标量乘入口。 -/
def g2Mul (pt : G2Pt) (k : Nat) : G2Pt := g2MulAux pt k none

/-! ## 0044.1 §7.2 g)/h)：生成元的曲线方程与阶检验（Bool 判定版） -/

/-- P1 ∈ E(Fq)：y² = x³ + 5。 -/
def p1OnCurve : Bool := subMod (P1.2 * P1.2) (P1.1 * P1.1 * P1.1 + B) == 0

/-- P2 ∈ E'(Fq2)：y² = x³ + 5u。 -/
def p2OnCurve : Bool :=
  let (px, py) := P2
  f2Sub (f2Mul py py) (f2Add (f2Mul px (f2Mul px px)) B2) == (0, 0)

/-! ## 0044.2 §5.4.2.2/§5.4.2.3（0044.4 §5.4.2.2/3 同构）：H1 / H2

密码杂凑辅助函数：H_i(pfx, Z, n) = (Ha mod (n−1)) + 1，其中
Ha = 最左 hlen 比特的 (H_v(pfx ∥ Z ∥ ct₁) ∥ H_v(pfx ∥ Z ∥ ct₂) ∥ …)，
hlen = 8·⌈5·⌈log₂ n⌉ / 32⌉（对 SM9 的 N 为 320 比特 = 40 字节，即两次 SM3），
ct 为 4 字节大端计数器自 1 起。H1 前缀 0x01，H2 前缀 0x02。 -/

/-- 4 字节大端计数器 ct（§5.4.2.1）。 -/
def ctBE (i : Nat) : Bytes :=
  [BitVec.ofNat 8 (i >>> 24), BitVec.ofNat 8 (i >>> 16),
   BitVec.ofNat 8 (i >>> 8), BitVec.ofNat 8 i]

/-- 比特串 → 整数（大端）。 -/
def bytesToNat (bs : Bytes) : Nat := bs.foldl (fun acc b => acc * 256 + b.toNat) 0

/-- 杂凑到整数（0044.2 §5.4.2.2/3；hlen 取整字节）。 -/
def hashToNat (pfx : Nat) (z : Bytes) (n : Nat) : Nat :=
  let hlenBits := 8 * ((5 * (Nat.log2 n + 1) + 31) / 32)
  let rounds := (hlenBits / 8 + 31) / 32
  let ha :=
    ((List.range rounds).map fun i =>
        (Gmt0004.sm3 ((BitVec.ofNat 8 pfx) :: z ++ ctBE (i + 1))).toList
    ).flatten
  bytesToNat (ha.take (hlenBits / 8)) % (n - 1) + 1

/-- H1（0044.2 §5.4.2.2，前缀 0x01）。 -/
def H1 (z : Bytes) (n := N) : Nat := hashToNat 1 z n

/-- H2（0044.2 §5.4.2.3，前缀 0x02）。 -/
def H2 (z : Bytes) (n := N) : Nat := hashToNat 2 z n

end Gmt0044
