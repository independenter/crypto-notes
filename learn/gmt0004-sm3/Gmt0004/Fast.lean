import Gmt0004.Lemmas

/-!
# GM/T 0004-2012 的加速孪生（UInt32 机器字）

仿 `notes/000014-standards/lean/Standards/Fips180/Fast.lean`：
主定义用 `BitVec 32`（便于 `decide +kernel` 与简洁证明），孪生用 `UInt32`
（编译后落到机器字运算），由 `@[csimp]` 定理逐层接回：
`toBitVec_rotl` → `map_schedule` → `rounds_eq` → `CF_eq` → `compress_eq`。
-/

namespace Gmt0004.Fast

open Gmt0004 Standards

/-- UInt32 上的 32 位循环左移（k < 32）。
    注意 UInt32 的移位量按 mod 32 解释，故右移量写 `(32 - k) % 32`，
    使 k = 0 时也得到 `x <<< 0 ||| x >>> 0 = x`。 -/
@[inline] def rotl (x : UInt32) (k : Nat) : UInt32 :=
  x <<< .ofNat k ||| x >>> .ofNat ((32 - k) % 32)

theorem toBitVec_rotl (x : UInt32) (k : Nat) (hk : k < 32) :
    (rotl x k).toBitVec = Gmt0004.rotl x.toBitVec k := by
  by_cases h0 : k = 0
  · subst k
    simp [rotl, Gmt0004.rotl,
      BitVec.rotateLeft_eq_rotateLeftAux_of_lt (by decide : 0 < 32),
      BitVec.rotateLeftAux, BitVec.ushiftRight_eq_zero (by decide : 32 ≤ 32)]
  · simp [rotl, Gmt0004.rotl, BitVec.rotateLeft_eq_rotateLeftAux_of_lt hk, BitVec.rotateLeftAux,
      UInt32.toBitVec_shiftLeft, UInt32.toBitVec_shiftRight, UInt32.toBitVec_or,
      Nat.mod_eq_of_lt hk, Nat.mod_eq_of_lt (show 32 - k < 32 by omega)]

@[inline] def P0f (x : UInt32) : UInt32 := x ^^^ rotl x 9 ^^^ rotl x 17
@[inline] def P1f (x : UInt32) : UInt32 := x ^^^ rotl x 15 ^^^ rotl x 23

theorem toBitVec_P0 (x : UInt32) : (P0f x).toBitVec = Gmt0004.P0 x.toBitVec := by
  simp [P0f, Gmt0004.P0, toBitVec_rotl]

theorem toBitVec_P1 (x : UInt32) : (P1f x).toBitVec = Gmt0004.P1 x.toBitVec := by
  simp [P1f, Gmt0004.P1, toBitVec_rotl]

@[inline] def Tjf (j : Fin 64) : UInt32 := if j.val < 16 then 0x79CC4519 else 0x7A879D8A
theorem toBitVec_Tj (j : Fin 64) : (Tjf j).toBitVec = Gmt0004.Tj j.val := by
  simp [Tjf, Gmt0004.Tj, apply_ite UInt32.toBitVec]

@[inline] def fff (j : Fin 64) (x y z : UInt32) : UInt32 :=
  if j.val < 16 then x ^^^ y ^^^ z else (x &&& y) ||| (x &&& z) ||| (y &&& z)
theorem toBitVec_ff (j : Fin 64) (x y z : UInt32) :
    (fff j x y z).toBitVec = Gmt0004.ff j.val x.toBitVec y.toBitVec z.toBitVec := by
  simp [fff, Gmt0004.ff, apply_ite UInt32.toBitVec]

@[inline] def ggg (j : Fin 64) (x y z : UInt32) : UInt32 :=
  if j.val < 16 then x ^^^ y ^^^ z else (x &&& y) ||| (~~~ x &&& z)
theorem toBitVec_gg (j : Fin 64) (x y z : UInt32) :
    (ggg j x y z).toBitVec = Gmt0004.gg j.val x.toBitVec y.toBitVec z.toBitVec := by
  simp [ggg, Gmt0004.gg, apply_ite UInt32.toBitVec]

/-- §5.3.2(b)：UInt32 版消息扩展 W_j，0 ≤ j < 68。 -/
def schedule (M : Vector Word 16) : (t : Nat) → Vector UInt32 t
  | 0 => #v[]
  | t + 1 =>
    let W := schedule M t
    W.push (if h : t ≤ 15 then .ofBitVec (M[t]'(by omega))
            else P1f (W[t - 16] ^^^ W[t - 9] ^^^ rotl W[t - 3] 15)
                 ^^^ rotl W[t - 13] 7 ^^^ W[t - 6])

theorem map_schedule (M : Vector Word 16) (t : Nat) :
    (schedule M t).map (·.toBitVec) = Gmt0004.schedule M t := by
  induction t with
  | zero => simp [schedule, Gmt0004.schedule]
  | succ t ih =>
    simp only [schedule, Gmt0004.schedule, Vector.map_push, ← ih, Vector.getElem_map]
    split
    · rfl
    · simp [toBitVec_P1, toBitVec_rotl]

/-- UInt32 版 W'_j = W_j ⊕ W_{j+4}。 -/
def wpOf (W : Vector UInt32 68) : Vector UInt32 64 :=
  .ofFn fun j => W[j.val] ^^^ W[j.val + 4]

theorem map_wpOf (W : Vector UInt32 68) :
    (wpOf W).map (·.toBitVec) = Gmt0004.wpOf (W.map (·.toBitVec)) := by
  ext j
  simp [wpOf, Gmt0004.wpOf]

/-- §5.3.3：UInt32 版 64 轮，返回寄存器的 BitVec 表示以便直接折叠回主定义。 -/
def rounds (W : Vector UInt32 68) (Wp : Vector UInt32 64) :
    List (Fin 64) → (UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32) →
      Gmt0004.Regs
  | [], (a, b, c, d, e, f, g, h) =>
    (a.toBitVec, b.toBitVec, c.toBitVec, d.toBitVec, e.toBitVec, f.toBitVec, g.toBitVec, h.toBitVec)
  | j :: js, (a, b, c, d, e, f, g, h) =>
    let ss1 := rotl (rotl a 12 + e + rotl (Tjf j) (j.val % 32)) 7
    let ss2 := ss1 ^^^ rotl a 12
    let tt1 := fff j a b c + d + ss2 + Wp[j]
    let tt2 := ggg j e f g + h + ss1 + W[j]
    rounds W Wp js (tt1, a, rotl b 9, c, P0f tt2, e, rotl f 19, g)

/-- UInt32 八元组 → BitVec 八元组。 -/
def toRegs : (UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32) → Gmt0004.Regs
  | (a, b, c, d, e, f, g, h) =>
    (a.toBitVec, b.toBitVec, c.toBitVec, d.toBitVec, e.toBitVec, f.toBitVec, g.toBitVec, h.toBitVec)

theorem rounds_eq (W : Vector UInt32 68) (Wp : Vector UInt32 64) (ts : List (Fin 64))
    (s0 : UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32 × UInt32) :
    rounds W Wp ts s0 =
      ts.foldl (fun s j => Gmt0004.round j W[j.val].toBitVec Wp[j.val].toBitVec s) (toRegs s0) := by
  induction ts generalizing s0 with
  | nil => rcases s0 with ⟨a, b, c, d, e, f, g, h⟩; rfl
  | cons j js ih =>
    rcases s0 with ⟨a, b, c, d, e, f, g, h⟩
    rw [rounds, ih]
    simp [Gmt0004.round, toRegs, toBitVec_rotl, toBitVec_P0, toBitVec_ff, toBitVec_gg, toBitVec_Tj,
      Nat.mod_lt j.val (by decide : 0 < 32)]

/-- §5.3.3：UInt32 版压缩函数 CF。 -/
def CFregs (V : Gmt0004.State) (M : Vector Word 16) : Gmt0004.Regs :=
  let W := schedule M 68
  let Wp := wpOf W
  rounds W Wp (List.finRange 64)
    (.ofBitVec V[0], .ofBitVec V[1], .ofBitVec V[2], .ofBitVec V[3],
     .ofBitVec V[4], .ofBitVec V[5], .ofBitVec V[6], .ofBitVec V[7])

def CF (V : Gmt0004.State) (M : Vector Word 16) : Gmt0004.State :=
  let s := CFregs V M
  #v[s.1 ^^^ V[0], s.2.1 ^^^ V[1], s.2.2.1 ^^^ V[2], s.2.2.2.1 ^^^ V[3],
     s.2.2.2.2.1 ^^^ V[4], s.2.2.2.2.2.1 ^^^ V[5], s.2.2.2.2.2.2.1 ^^^ V[6],
     s.2.2.2.2.2.2.2 ^^^ V[7]]

theorem CFregs_eq (V : Gmt0004.State) (M : Vector Word 16) :
    Gmt0004.CFregs V M = CFregs V M := by
  simp [Gmt0004.CFregs, CFregs, rounds_eq, toRegs, Gmt0004.rounds,
    ← map_schedule, ← map_wpOf]

@[csimp] theorem CF_eq : @Gmt0004.CF = @CF := by
  funext V M
  simp [Gmt0004.CF, CF, CFregs_eq]

/-- §5.3.1：UInt32 版迭代压缩，直接按 64 字节分组解析并压缩。 -/
def compress (V : Gmt0004.State) (bs : Bytes) : Gmt0004.State :=
  (List.range (bs.length / 64)).foldl
    (fun V i => CF V (Gmt0004.blockWords bs (i * 64))) V

@[csimp] theorem compress_eq : @Gmt0004.compress = @compress := by
  funext V bs
  simp [Gmt0004.compress, compress, CF_eq]

end Gmt0004.Fast
