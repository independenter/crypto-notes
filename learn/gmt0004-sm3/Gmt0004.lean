import Standards.Basic

/-!
# GM/T 0004-2012 SM3 密码杂凑算法：逐条转写（学习工作区）

对照原文：`D:\workspace\GM-Standards\output_gmt\GMT 0004-2012 SM3密码杂凑算法.md`
（GB/T 32905-2016 为其升级国标，departure 处参考）。

结构仿 `notes/000014-standards/lean/Standards/Fips180.lean`：§5.3.2(b) 的 W_j 用
push 型 `schedule M t`（下标取元素由 `getElem_schedule` 引理给出），§5.3.3 的 64 轮
用 `List.finRange 64` 上的 `foldl`（闭式 `CF_eq` 在 `Gmt0004/Lemmas.lean`），
§5.3.1 的迭代压缩同样写成 `foldl`（`Gmt0004/Fast.lean` 用 UInt32 加速孪生接回）。

已记录的 departure（详见 `Gmt0004/clauses.tsv`）：
1. 转录源 md 在第 6→7 页交界**丢失公式**：§5.3.2(b) 的 W_j 公式、§5.3.3 前半的
   SS1/SS2/TT1/TT2 计算式整段缺失。本转写按 md 附录 A 完整的 W/W'/逐轮中间值表逐位
   还原，并经 GB/T 32905 附录 A（"abc"）与附录2 自检向量双 KAT 验证（见 `Gmt0004/Kernel.lean`）。
2. md A.1.5 杂凑值行两处 OCR 错：第 3 字 d112d4b1（应 d1f2d46b）、第 6 字 5ef217a2
   （应 5cf2f7a2）；A.1 的逐轮中间值表完整可用（j=52 行 "61felcab" 混入非十六进制
   字符，应读 61fe1cab）。
3. §3 符号表将 ∧/∨ 印作 Λ/V（OCR）；`<<k` 即 32 位循环左移，映射为 `BitVec.rotateLeft`。

Python 参考实现先于 Lean 转写验证：SM3("abc") 与附录2 KAT 均命中后才落 Lean（先验证后转写）。
-/

namespace Gmt0004

open Standards

/-- §3「+ : mod 2³² 比特算术加」隐含：字 = 32 比特组，BitVec 加法天然回绕。 -/
abbrev Word := BitVec 32

/-- §5.3.3 压缩函数与 §5.3.1 迭代的八字状态。 -/
abbrev State := Vector Word 8

/-- §5.3.3 每一轮更新的八个工作字（仿 Fips180/Lemmas.lean 的寄存器元组）。 -/
abbrev Regs := Word × Word × Word × Word × Word × Word × Word × Word

/-- §4.1 初始值 IV。 -/
def IV : State := #v[
  0x7380166F, 0x4914B2B9, 0x172442D7, 0xDA8A0600,
  0xA96F30BC, 0x163138AA, 0xE38DEE4D, 0xB0FB0E4E]

/-- §4.2 常量 T_j：0 ≤ j ≤ 15 取 79cc4519；16 ≤ j ≤ 63 取 7a879d8a。 -/
def Tj (j : Nat) : Word := if j < 16 then 0x79CC4519 else 0x7A879D8A

/-- §3 符号 `<<k`：32 位循环左移 k 位。 -/
def rotl (x : Word) (k : Nat) : Word := x.rotateLeft k

/-- §4.3 布尔函数 FF_j。 -/
def ff (j : Nat) (x y z : Word) : Word :=
  if j < 16 then x ^^^ y ^^^ z else (x &&& y) ||| (x &&& z) ||| (y &&& z)

/-- §4.3 布尔函数 GG_j。 -/
def gg (j : Nat) (x y z : Word) : Word :=
  if j < 16 then x ^^^ y ^^^ z else (x &&& y) ||| (~~~ x &&& z)

/-- §4.4 置换函数 P0：`X ⊕ (X<<<9) ⊕ (X<<<17)`。 -/
def P0 (x : Word) : Word := x ^^^ rotl x 9 ^^^ rotl x 17

/-- §4.4 置换函数 P1：`X ⊕ (X<<<15) ⊕ (X<<<23)`。 -/
def P1 (x : Word) : Word := x ^^^ rotl x 15 ^^^ rotl x 23

/-- §5.2 填充：消息末尾先添比特 1（字节层面为 0x80），再添 k 个 0 使
    l + 1 + k ≡ 448 (mod 512)，最后添 64 位比特串表示长度 l（大端）。
    字节层面：追加 z 个零字节，z = (55 − l/8) mod 64。
    注意用 `Standards.mod`（整数取模，结果落在 Fin 64），Nat 的截断减法 `%`
    在 m.length > 55 时会错（旧版 bug，见交接文档 §4）。 -/
def pad (m : Bytes) : Bytes :=
  let z := (Standards.mod ((55 : Int) - (m.length : Int)) 64).val
  let lenBytes : Bytes := (List.range 8).map fun i =>
    (BitVec.ofNat 8 ((8 * m.length) >>> (56 - 8 * i)) : Byte)
  (m ++ [0x80] ++ List.replicate z (0x00 : Byte)) ++ lenBytes

/-- §5.3.2(a)：512 位分组 → 16 个字（大端）。 -/
def blockWords (bs : Bytes) (off : Nat) : Vector Word 16 :=
  .ofFn fun i : Fin 16 =>
    BitVec.ofNat 32 (bs.getD (off + 4 * i.val) 0).toNat <<< 24 ^^^
    BitVec.ofNat 32 (bs.getD (off + 4 * i.val + 1) 0).toNat <<< 16 ^^^
    BitVec.ofNat 32 (bs.getD (off + 4 * i.val + 2) 0).toNat <<< 8 ^^^
    BitVec.ofNat 32 (bs.getD (off + 4 * i.val + 3) 0).toNat

/-- §5.3.2(b)：消息扩展 W_j，0 ≤ j < 68，共 16 + 52 个字。
    departure 1：源 md 丢本公式，按附录 A 的 W 表还原：
    `W_j = P1(W_{j-16} ⊕ W_{j-9} ⊕ (W_{j-3} <<< 15)) ⊕ (W_{j-13} <<< 7) ⊕ W_{j-6}`。
    仿 Fips180.schedule 写成 push 型递归，取元素性质见 `Gmt0004/Lemmas.lean`。 -/
def schedule (M : Vector Word 16) : (t : Nat) → Vector Word t
  | 0 => #v[]
  | t + 1 =>
    let W := schedule M t
    W.push (if h : t ≤ 15 then M[t]'(by omega)
            else P1 (W[t - 16] ^^^ W[t - 9] ^^^ rotl W[t - 3] 15)
                 ^^^ rotl W[t - 13] 7 ^^^ W[t - 6])

/-- W'_j = W_j ⊕ W_{j+4}（j = 0,…,63），md 附录 A 的 W' 表。 -/
def wpOf (W : Vector Word 68) : Vector Word 64 :=
  .ofFn fun j => W[j.val] ^^^ W[j.val + 4]

/-- §5.3.3 压缩函数的一轮（j = 0,…,63），作用于输入状态 `(A,B,C,D,E,F,G,H)`。
    SS1 = ((A<<<12) + E + (T_j <<< (j mod 32))) <<< 7；
    SS2 = SS1 ⊕ (A<<<12)；
    TT1 = FF_j(A,B,C) + D + SS2 + W'_j；
    TT2 = GG_j(E,F,G) + H + SS1 + W_j；
    A←TT1, B←A, C←B<<<9, D←C, E←P0(TT2), F←E, G←F<<<19, H←G。
    departure 1：SS1/SS2/TT1/TT2 公式在源 md 第 6→7 页交界丢失，按附录 A
    逐轮中间值表还原（"abc" 的 64 轮 A…H 逐位一致）。 -/
def round (j : Fin 64) (Wj Wpj : Word) : Regs → Regs
  | (a, b, c, d, e, f, g, h) =>
    let ss1 := rotl (rotl a 12 + e + rotl (Tj j.val) (j.val % 32)) 7
    let ss2 := ss1 ^^^ rotl a 12
    let tt1 := ff j.val a b c + d + ss2 + Wpj
    let tt2 := gg j.val e f g + h + ss1 + Wj
    (tt1, a, rotl b 9, c, P0 tt2, e, rotl f 19, g)

/-- §5.3.3 压缩函数 CF：64 轮后做 `V ⊕ ABCDEFGH`（逐字异或，不是模 2³² 加）的末轮反馈。
    旧版缺此反馈且返回裸元组，已按交接文档 §4 修正。 -/
def rounds (V : State) (W : Vector Word 68) : Regs :=
  let Wp := wpOf W
  (List.finRange 64).foldl (fun s j => round j W[j.val] Wp[j.val] s)
    (V[0], V[1], V[2], V[3], V[4], V[5], V[6], V[7])

def CFregs (V : State) (M : Vector Word 16) : Regs :=
  let W := schedule M 68
  rounds V W

def CF (V : State) (M : Vector Word 16) : State :=
  let s := CFregs V M
  #v[s.1 ^^^ V[0], s.2.1 ^^^ V[1], s.2.2.1 ^^^ V[2], s.2.2.2.1 ^^^ V[3],
     s.2.2.2.2.1 ^^^ V[4], s.2.2.2.2.2.1 ^^^ V[5], s.2.2.2.2.2.2.1 ^^^ V[6],
     s.2.2.2.2.2.2.2 ^^^ V[7]]

/-- 从填充后消息的 `off` 字节偏移取一个 512 位分组并扩展成 68 字。 -/
def expand (bs : Bytes) (off : Nat) : Vector Word 68 :=
  schedule (blockWords bs off) 68

/-- §5.3.1 迭代压缩：逐 512 位分组顺序压缩，V⁽⁰⁾ = IV，
    V⁽ⁱ⁾ = CF(V⁽ⁱ⁻¹⁾, B⁽ⁱ⁻¹⁾)，i = 1,…,n，n = m'/64。 -/
def compress (V : State) (bs : Bytes) : State :=
  (List.range (bs.length / 64)).foldl (fun V i => CF V (blockWords bs (i * 64))) V

/-- §5.4：杂凑值 = 压缩结果 V⁽ⁿ⁾，字大端转 32 字节。 -/
def ofWordsBE (ws : State) : Vector Byte 32 :=
  .ofFn fun i =>
    let w := ws[i.val / 4]'(by have := i.isLt; omega)
    BitVec.ofNat 8 ((w >>> (24 - 8 * (i.val % 4))) &&& 0xFF).toNat

/-- §5.1：SM3 杂凑（填充 → 迭代压缩 → 输出）。 -/
def sm3 (m : Bytes) : Vector Byte 32 :=
  ofWordsBE (compress IV (pad m))

end Gmt0004
