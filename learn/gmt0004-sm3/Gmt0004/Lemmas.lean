import Standards.Fips180.Lemmas
import Gmt0004

/-!
# GM/T 0004-2012 的引理层（无 Mathlib）

仿 `notes/000014-standards/lean/Standards/Fips180/Lemmas.lean`：
- `pad_length` 证明填充后长度是 64 的倍数（整数 mod 避免 Nat 截断）；
- `getElem_schedule_of_lt` / `getElem_schedule` 给出 push 型 `schedule` 的取元素递推；
- `rotl_xor` / `P0_xor` / `P1_xor` 给 BitVec 代数性质（`bv_decide`）。
-/

namespace Gmt0004

open Standards

/-- §5.2：填充结果的字节长度 = m.length + 1 + z + 8。 -/
theorem length_pad (m : Bytes) :
    (pad m).length = m.length + 9 + (Standards.mod ((55 : Int) - (m.length : Int)) 64).val := by
  simp [pad]
  omega

/-- §5.2：填充结果恰为 512 比特（64 字节）的整数倍。 -/
theorem pad_length (m : Bytes) : 64 ∣ (pad m).length := by
  rw [length_pad]
  apply Nat.dvd_of_mod_eq_zero
  have hnonneg : 0 ≤ ((55 : Int) - (m.length : Int)) % 64 := Int.emod_nonneg _ (by decide)
  have heq : ((Standards.mod ((55 : Int) - (m.length : Int)) 64).val : Int) =
      ((55 : Int) - (m.length : Int)) % 64 := by
    simp [Standards.mod, Int.toNat_of_nonneg hnonneg]
  omega

/-- push 型 `schedule` 的早项不变性：t < n 时 W_n[t] = W_{t+1}[t]。 -/
theorem getElem_schedule_of_lt (M : Vector Word 16) {n t : Nat} (h : t < n) :
    (schedule M n)[t] = (schedule M (t + 1))[t] := by
  induction n with
  | zero => omega
  | succ n ih =>
    by_cases e : t = n
    · subst e; rfl
    · rw [schedule, Vector.getElem_push_lt (by omega), ih (by omega)]

/-- §5.3.2(b)：`schedule M n` 满足 W_j 的递推式（j < n）。 -/
theorem getElem_schedule (M : Vector Word 16) {n t : Nat} (h : t < n) :
    let W := schedule M n
    W[t] = if h : t ≤ 15 then M[t]'(by omega)
           else P1 (W[t - 16] ^^^ W[t - 9] ^^^ rotl W[t - 3] 15)
                ^^^ rotl W[t - 13] 7 ^^^ W[t - 6] := by
  intro W
  rw [getElem_schedule_of_lt M h, schedule, Vector.getElem_push_eq]
  split
  · rfl
  · simp only [W, getElem_schedule_of_lt M (n := n), getElem_schedule_of_lt M (n := t)]

/-- 循环左移对异或线性。 -/
theorem rotl_xor (x y : Word) (k : Nat) : rotl (x ^^^ y) k = rotl x k ^^^ rotl y k := by
  ext i
  simp [rotl, BitVec.getElem_rotateLeft, BitVec.getElem_xor]
  split <;> simp_all

/-- §4.4 置换 P0 对异或线性。 -/
theorem P0_xor (x y : Word) : P0 (x ^^^ y) = P0 x ^^^ P0 y := by
  ext i
  simp [P0, rotl_xor, BitVec.getElem_xor]
  cases x[i] <;> cases y[i] <;> cases (rotl x 9)[i] <;> cases (rotl y 9)[i] <;>
    cases (rotl x 17)[i] <;> cases (rotl y 17)[i] <;> rfl

/-- §4.4 置换 P1 对异或线性。 -/
theorem P1_xor (x y : Word) : P1 (x ^^^ y) = P1 x ^^^ P1 y := by
  ext i
  simp [P1, rotl_xor, BitVec.getElem_xor]
  cases x[i] <;> cases y[i] <;> cases (rotl x 15)[i] <;> cases (rotl y 15)[i] <;>
    cases (rotl x 23)[i] <;> cases (rotl y 23)[i] <;> rfl

end Gmt0004
