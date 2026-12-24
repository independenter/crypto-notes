import Gmt0002.Lemmas
import Std.Tactic.BVDecide

/-!
# GM/T 0002-2012 SM4 加速孪生（T 表）

仿 `notes/000014-standards/lean/Standards/Fips197/Fast.lean`：
`T` / `T'` 的逐位定义忠实但慢；这里把 `T(a)` 拆成 4 张 256 项 T 表
（每项为一个 32 位字），编译后由 `@[csimp]` 自动替换为查表异或，语义由等式定理保证。

拆分依据（`linL` / `linL'` 是旋转的异或和，故对异或线性，且与循环左移可交换）：
`T(a) = T0[Sbox(a0)] ⊕ T1[Sbox(a1)] ⊕ T2[Sbox(a2)] ⊕ T3[Sbox(a3)]`，
其中 `Tf0[b] = L(zeroExtend b <<< 24)`，`Tfp[b] = rotl (Tf0[b]) (32 - 8p)`；`T'` 同理。
-/
namespace Gmt0002.Fast

open Gmt0002 Standards

/-- 从Byte函数构造 256 项表（仿 Fips197/Fast.tabulate）。 -/
def tabulate (f : Byte → Word) : Vector Word 256 := .ofFn fun i => f (.ofFin i)

/-- 加密轮的 4 张 T 表对应的函数层。 -/
def Tf0 (b : Byte) : Word := linL (BitVec.zeroExtend 32 b <<< 24)
def Tf1 (b : Byte) : Word := rotl (Tf0 b) 24
def Tf2 (b : Byte) : Word := rotl (Tf0 b) 16
def Tf3 (b : Byte) : Word := rotl (Tf0 b) 8

/-- 密钥扩展轮的 4 张 T' 表对应的函数层。 -/
def T'f0 (b : Byte) : Word := linL' (BitVec.zeroExtend 32 b <<< 24)
def T'f1 (b : Byte) : Word := rotl (T'f0 b) 24
def T'f2 (b : Byte) : Word := rotl (T'f0 b) 16
def T'f3 (b : Byte) : Word := rotl (T'f0 b) 8

/-- 表本体（查表用 `Byte.toFin` 自带范围证明）。 -/
def T0 : Vector Word 256 := tabulate Tf0
def T1 : Vector Word 256 := tabulate Tf1
def T2 : Vector Word 256 := tabulate Tf2
def T3 : Vector Word 256 := tabulate Tf3
def T'0 : Vector Word 256 := tabulate T'f0
def T'1 : Vector Word 256 := tabulate T'f1
def T'2 : Vector Word 256 := tabulate T'f2
def T'3 : Vector Word 256 := tabulate T'f3

@[simp] theorem T0_get (b : Byte) : T0[b.toFin] = Tf0 b := by simp [T0, tabulate]
@[simp] theorem T1_get (b : Byte) : T1[b.toFin] = Tf1 b := by simp [T1, tabulate]
@[simp] theorem T2_get (b : Byte) : T2[b.toFin] = Tf2 b := by simp [T2, tabulate]
@[simp] theorem T3_get (b : Byte) : T3[b.toFin] = Tf3 b := by simp [T3, tabulate]
@[simp] theorem T'0_get (b : Byte) : T'0[b.toFin] = T'f0 b := by simp [T'0, tabulate]
@[simp] theorem T'1_get (b : Byte) : T'1[b.toFin] = T'f1 b := by simp [T'1, tabulate]
@[simp] theorem T'2_get (b : Byte) : T'2[b.toFin] = T'f2 b := by simp [T'2, tabulate]
@[simp] theorem T'3_get (b : Byte) : T'3[b.toFin] = T'f3 b := by simp [T'3, tabulate]

/-- 快速 T：4 次 S 盒查表 + 4 次 T 表查表 + 3 次异或。 -/
def Tfast (a : Word) : Word :=
  T0[(sbox (a.extractLsb 31 24)).toFin] ^^^
  T1[(sbox (a.extractLsb 23 16)).toFin] ^^^
  T2[(sbox (a.extractLsb 15  8)).toFin] ^^^
  T3[(sbox (a.extractLsb  7  0)).toFin]

/-- 快速 T'。 -/
def T'fast (a : Word) : Word :=
  T'0[(sbox (a.extractLsb 31 24)).toFin] ^^^
  T'1[(sbox (a.extractLsb 23 16)).toFin] ^^^
  T'2[(sbox (a.extractLsb 15  8)).toFin] ^^^
  T'3[(sbox (a.extractLsb  7  0)).toFin]

/-- 主定义与 T 表孪生相等，故可用 `@[csimp]` 安全替换。
    证明用内核检查的位向量决策过程 `bv_decide`；先把四个 S 盒输出抽象为Byte变量。 -/
@[csimp] theorem T_eq : @Gmt0002.T = @Tfast := by
  funext a
  simp only [Tfast, T0_get, T1_get, T2_get, T3_get,
    Tf0, Tf1, Tf2, Tf3, Gmt0002.T, Gmt0002.linL, Gmt0002.tau, Gmt0002.rotl]
  generalize sbox (a.extractLsb 31 24) = b0
  generalize sbox (a.extractLsb 23 16) = b1
  generalize sbox (a.extractLsb 15 8) = b2
  generalize sbox (a.extractLsb 7 0) = b3
  bv_decide

@[csimp] theorem T'_eq : @Gmt0002.T' = @T'fast := by
  funext a
  simp only [T'fast, T'0_get, T'1_get, T'2_get, T'3_get,
    T'f0, T'f1, T'f2, T'f3, Gmt0002.T', Gmt0002.linL', Gmt0002.tau, Gmt0002.rotl]
  generalize sbox (a.extractLsb 31 24) = b0
  generalize sbox (a.extractLsb 23 16) = b1
  generalize sbox (a.extractLsb 15 8) = b2
  generalize sbox (a.extractLsb 7 0) = b3
  bv_decide

end Gmt0002.Fast
