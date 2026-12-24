import Standards.Field
import Standards.Curve
import Gmt0004

/-!
# GM/T 0003-2012 SM2 椭圆曲线公钥密码算法：逐条转写（学习工作区 · MVP）

对照原文：`D:\workspace\GM-Standards\output_gmt\GMT 0003.1~0003.5-2012`。
本工作区覆盖：Part 5 参数 + Part 1 域与曲线（经正库抽象）+ Part 2 §7.1 验签（B5–B7）
+ Part 4 §7.1 解密（B1–B7）。签名生成与加密方向需要随机数 k，向量化工作区不转写
（omitted，见 clauses.tsv）；Part 3 密钥交换无 KAT，同 omitted。

## 「用正库已证明的定理加速子过程」（本工作区的核心练习）

- 域运算与模逆：直接实例化正库 `Standards.GF p`（`Inv = x^(p-2)`，费马小定理；
  「GF p 是域」在正库 theorems/Theorems/Field.lean 中已证明）。自写 Nat+mod 的慢实现
  仅作对照（学习日志的 Python 版即其原型），正式定义全部走正库。
- 点加 / 点乘：直接实例化正库 `Standards.Weierstrass`（y² = x³ + ax + b，正是 SM2
  曲线形式；群律正确性在 theorems/Theorems/Curve.lean 已证明），点乘用其
  `iterate` 平方-乘实现。

## departure（详见 Gmt0003/clauses.tsv；锁定依据 = 曲线方程 + n·G=O + 双 KAT）

md 参数区两份表各含多处 OCR 错：
1. `a` 两处均误印为 p 的值（正确 a = p−3，末组 FFFFFFFC）。
2. `b` 第一份两字错（4D5A9F1B 应 4D5A9E4B；45AB8F92 应 15AB8F92），第二份更碎
  （4D5A0E1B / CF650A7 / F397905 / 15A8F92 / D0B1B1）。
3. `x_G` 第一份 8FE30BEF 应 8FE30BBF。
4. `y_G` 第一份 59D0CFE3 应 59BDCEE3（看似「干净」的那行反而是错的）。
5. `n` 第一份首组残缺（FFFFFFF）；第二份首组 FFFFFFFF 应 FFFFFFFE。
6. GMT 0003.2 附录 A 的测试曲线（8542D69E…）参数完整一致，n·G=O 通过。

KAT 来源：KatVectors.java（送检材料附录2，标准曲线）+ GMT 0003.2 附录 A（测试曲线，
含随机数 k，签名方向可完整复现）。Python 参考实现先行验证全部命中后才落 Lean。
-/

namespace Gmt0003

open Standards

/-! ## GMT 0003.5 §4?：Fp-256 系统参数（经 KAT 锁定的一致集，见文件头 departure） -/

def P : Nat := 0xFFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00000000FFFFFFFFFFFFFFFF
def A : Nat := 0xFFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF00000000FFFFFFFFFFFFFFFC
def B : Nat := 0x28E9FA9E9D9F5E344D5A9E4BCF6509A7F39789F515AB8F92DDBCBD414D940E93
def N : Nat := 0xFFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFF7203DF6B21C6052B53BBF40939D54123
def GX : Nat := 0x32C4AE2C1F1981195F9904466A39C9948FE30BBFF2660BE1715A4589334C74C7
def GY : Nat := 0xBC3736A2F4F6779C59BDCEE36B692153D0A9877CC62A474002DF32E52139F0A0

/-- Part 1：域 F_p = GF p（正库定义，含已证明的 Inv）。 -/
instance : NeZero P := ⟨by decide⟩
abbrev Fp := GF P

/-- Part 1：曲线 y² = x³ + ax + b（a = p−3，b 如上）。 -/
def curve : Weierstrass Fp := ⟨GF.ofNat P A, GF.ofNat P B⟩

/-- Part 5：基点 G（无穷远点记 none，正库约定）。 -/
def Gp : Option (Fp × Fp) :=
  some (GF.ofNat P GX, GF.ofNat P GY)

/-- 余因子 h = 1（Part 5 参数表），解密 B2 的 [h]C1 即 C1 本身。 -/
def cofactorH : Nat := 1

/-! ## 工具：Nat ↔ 32 字节（大端） -/

/-- 32 位大端字节串（Part 1 §4.2.5：整数 → 比特串）。 -/
def natBE (n : Nat) : Bytes :=
  (List.range 32).map fun i => BitVec.ofNat 8 (n >>> (8 * (31 - i)))

/-- 比特串 → 整数（Part 1 §4.2.4，大端）。 -/
def bytesToNat (bs : Bytes) : Nat := bs.foldl (fun acc b => acc * 256 + b.toNat) 0

/-! ## GMT 0003.4 §5.4.3：密钥派生函数 KDF（用 Gmt0004 的 SM3） -/

/-- KDF(Z, klen)：t = SM3(Z ∥ ct32) 拼接后取前 klen 比特。
    本工作区仅实现 klen 为 8 的倍数的情形（两条 KAT 均如此）；非整字节留 TODO。 -/
def kdf (z : Bytes) (klen : Nat) : Bytes :=
  let ct (i : Nat) : Bytes :=
    [BitVec.ofNat 8 (i >>> 24), BitVec.ofNat 8 (i >>> 16),
     BitVec.ofNat 8 (i >>> 8), BitVec.ofNat 8 i]
  let rounds := (klen + 255) / 256
  ((List.range rounds).map (fun i => (Gmt0004.sm3 (z ++ ct (i + 1))).toList)).flatten
    |>.take (klen / 8)

/-! ## GMT 0003.2 §7.1：签名验证（B5–B7；B3/B4 由向量的 e′ 覆盖）
    对任意曲线/阶/基点泛型——附录 A 测试曲线与 §5 标准曲线共用同一份转写。 -/

/-- 验签核：B5 t = (r+s) mod n（t ≠ 0）；B6 (x₁′,y₁′) = [s]G + [t]PA；
    B7 R = (e + x₁′) mod n，检验 R = r。B1/B2 的范围检查一并在内。
    对任意素域 p 泛型：§5 标准曲线与附录 A 测试曲线共用同一份转写。 -/
def verify {p : Nat} [NeZero p] (W : Weierstrass (GF p)) (n : Nat)
    (Gp PA : Option (GF p × GF p)) (e r s : Nat) : Bool :=
  if r = 0 ∨ s = 0 ∨ r ≥ n ∨ s ≥ n then false else
  let t := (r + s) % n
  if t = 0 then false else
  match W.mul s Gp, W.mul t PA with
  | some p1, some p2 =>
    match W.add p1 p2 with
    | some (x1', _) => ((e + x1'.val) % n) == r
    | none => false
  | _, _ => false

/-- 标准曲线上的验签入口。 -/
def verifyStd (e r s : Nat) (PA : Option (Fp × Fp)) : Bool :=
  verify curve N Gp PA e r s

/-! ## GMT 0003.4 §7.1：解密（B1–B7）。C = C1 ∥ C3 ∥ C2，C1 为 64 字节非压缩点。 -/

/-- 曲线方程的 Bool 判定（Fp 上相等可判定，但 `Weierstrass.OnCurve` 的 Prop 形式
    没有自动派生的 Decidable 实例；用 Bool 版本保持 `decide +kernel` 可计算）。 -/
def onCurveBool (W : Weierstrass Fp) (P : Fp × Fp) : Bool :=
  (P.2 ^ 2) == (P.1 ^ 3 + W.a * P.1 + W.b)

/-- 解密：成功返回明文 M′，任何一步失败返回 none。 -/
def decrypt (dB : Nat) (C : Bytes) : Option Bytes :=
  -- B1：C1 前两坐标，并检验曲线方程
  let x := GF.ofNat P (bytesToNat (C.take 32))
  let y := GF.ofNat P (bytesToNat ((C.drop 32).take 32))
  let c1 : Option (Fp × Fp) := some (x, y)
  if ! onCurveBool curve (x, y) then none else
  -- B2：S = [h]C1，h = 1，故 S = C1；仅需 C1 ≠ 无穷远点
  -- B3：[dB]C1 = (x₂, y₂)
  match curve.mul dB c1 with
  | none => none
  | some (x2, y2) =>
    let x2b := natBE x2.val
    let y2b := natBE y2.val
    -- B4：t = KDF(x₂ ∥ y₂, klen)，klen = C2 的比特长度
    let klen := (C.length - 96) * 8
    let t := kdf (x2b ++ y2b) klen
    if (t.all (fun b => b == 0x00)) then none else
    -- B5：M′ = C2 ⊕ t
    let c2 := (C.drop 96).take t.length
    let m' := c2.zipWith (· ^^^ ·) t
    -- B6：u = Hash(x₂ ∥ M′ ∥ y₂)，检验 u = C3
    let c3 := (C.drop 64).take 32
    if (Gmt0004.sm3 (x2b ++ m' ++ y2b)).toList == c3 then
      -- B7：输出明文
      some m'
    else none

end Gmt0003
