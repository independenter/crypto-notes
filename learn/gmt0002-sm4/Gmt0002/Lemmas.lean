import Gmt0002
import Std.Tactic.BVDecide

/-!
# GM/T 0002-2012 SM4 引理（无 Mathlib）

仿 `notes/000014-standards/lean/Standards/Fips197/Lemmas.lean`：
表驱动证明用 `decide +kernel` 加 `forall_byte`（枚举 256 个字节），
位向量代数用内核检查的 `bv_decide`。所有证明只依赖 Lean 三个标准公理。
-/
namespace Gmt0002.Lemmas

open Gmt0002 Standards

/-- 对全部 256 个字节成立等价于对 `Fin 256` 枚举成立。 -/
theorem forall_byte {P : Byte → Prop} (h : ∀ i : Fin 256, P (.ofFin i)) (b : Byte) : P b :=
  h b.toFin

/-- §6.2(1)：S 盒查表与表项的关系（表即定义，故为 rfl）。 -/
theorem SBOX_eq (b : Byte) : sbox b = SBOX[b.toFin] := rfl

/-- §6.2(1)：S 盒的逆表（逐项枚举定义）。 -/
def INV_SBOX : Vector Byte 256 :=
  .ofFn fun i =>
    let y := (.ofFin i : Byte)
    (List.range 256).findSome? (fun j =>
      if sbox (.ofNat 8 j) = y then some (.ofNat 8 j) else none) |>.getD 0

/-- §6.2(1)：逆表确实还原原字节，即 sbox 为单射（S 盒是置换）。 -/
theorem INV_SBOX_sbox (b : Byte) : INV_SBOX[(sbox b).toFin] = b := by
  revert b
  apply forall_byte
  decide +kernel

/-- §6.2(1)：逆表与 sbox 互逆。 -/
theorem sbox_INV_SBOX (b : Byte) : sbox (INV_SBOX[b.toFin]) = b := by
  revert b
  apply forall_byte
  decide +kernel

/-- §6.2(1)：τ 按字节分解为四个单字节 S 盒输出的组合。 -/
theorem tau_eq (a : Word) :
    tau a =
      BitVec.zeroExtend 32 (sbox (a.extractLsb 31 24)) <<< 24 ^^^
      BitVec.zeroExtend 32 (sbox (a.extractLsb 23 16)) <<< 16 ^^^
      BitVec.zeroExtend 32 (sbox (a.extractLsb 15  8)) <<<  8 ^^^
      BitVec.zeroExtend 32 (sbox (a.extractLsb  7  0)) := rfl

/-- §6.2(2)：L 对异或线性（T 表拆分的依据）。 -/
theorem linL_xor (u v : Word) : linL (u ^^^ v) = linL u ^^^ linL v := by
  simp only [linL, rotl]
  bv_decide

/-- §7.3(1)：L' 对异或线性。 -/
theorem linL'_xor (u v : Word) : linL' (u ^^^ v) = linL' u ^^^ linL' v := by
  simp only [linL', rotl]
  bv_decide

end Gmt0002.Lemmas
