import Standards.Basic

/-!
# GM/T 0004-2012 SM3 密码杂凑算法：逐条转写（学习工作区）

对照原文：`D:\workspace\GM-Standards\output_gmt\GMT 0004-2012 SM3密码杂凑算法.md`
（GB/T 32905-2016 为其升级国标，departure 处参考）。

风格对齐 notes/000014-standards：`-- §x.y` 对应条款号；数组取元素用 `Array [i]!` /
`List.getD`（零证明、可计算、可 decide），「改成 Vector + bound 范围证明」留给 TODO 进阶。

已记录的 departure（详见 `Gmt0004/clauses.tsv`）：
1. 转录源 md 在第 6→7 页交界**丢失公式**：§5.3.2(b) 的 W_j 公式、§5.3.3 前半的
   SS1/SS2/TT1/TT2 计算式整段缺失。本转写按 md 附录 A 完整的 W/W'/逐轮中间值表逐位
   还原，并经 GB/T 32905 附录 A（"abc"）与附录2 自检向量双 KAT 验证（见 Kernel.lean）。
2. md A.1.5 杂凑值行两处 OCR 错：第 3 字 d112d4b1（应 d1f2d46b）、第 6 字 5ef217a2
   （应 5cf2f7a2）；A.1 的逐轮中间值表完整可用（j=52 行 "61felcab" 混入非十六进制
   字符，应读 61fe1cab）。
3. §3 符号表将 ∧/∨ 印作 Λ/V（OCR）；`<<k` 即 32 位循环左移，映射为 `BitVec.rotateLeft`。

Python 参考实现先于 Lean 转写验证：SM3("abc") 与附录2 KAT 均命中后才落 Lean（先验证后转写）。
-/

namespace Gmt0004

open Standards

/-- §2.5？字 = 32 比特组（md §3 符号「+ : mod 2³² 比特算术加」隐含）。 -/
abbrev Word := BitVec 32

/-- §4.1 初始值 IV。 -/
def IV : Array Word := #[0x7380166F, 0x4914B2B9, 0x172442D7, 0xDA8A0600,
                         0xA96F30BC, 0x163138AA, 0xE38DEE4D, 0xB0FB0E4E]

/-- §4.2 常量 T_j：0 ≤ j ≤ 15 取 79cc4519；16 ≤ j ≤ 63 取 7a879d8a。 -/
def Tj (j : Nat) : Word := if j < 16 then 0x79CC4519 else 0x7A879D8A

/-- §3 符号 `<<k`：32 位循环左移 k 位。 -/
def rotl (x : Word) (k : Nat) : Word := BitVec.rotateLeft x k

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
    字节层面：追加 z 个零字节，z = (55 − l/8) mod 64。 -/
def pad (m : Bytes) : Bytes :=
  m ++ [0x80] ++ List.replicate ((55 - m.length) % 64) (0x00 : Byte)
      ++ ((List.range 8).map fun i =>
            ((((8 * m.length >>> (56 - 8 * i)) % 256 : Nat) : Byte)))

/-- §5.3.2(a)：512 位分组 → 16 个字（大端）。 -/
def blockWords (bs : Bytes) (off : Nat) : Vector Word 16 :=
  .ofFn fun i : Fin 16 =>
    ((bs.getD (off + 4*i.val) 0).toNat : Word) <<< 24 ^^^
    ((bs.getD (off + 4*i.val + 1) 0).toNat : Word) <<< 16 ^^^
    ((bs.getD (off + 4*i.val + 2) 0).toNat : Word) <<< 8 ^^^
    ((bs.getD (off + 4*i.val + 3) 0).toNat : Word)

/-- §5.3.2(b)：消息扩展 W_j（j = 16,…,67）。
    departure 1：源 md 丢本公式，按附录 A 的 W 表还原：
    `W_j = P1(W_{j-16} ⊕ W_{j-9} ⊕ (W_{j-3} <<< 15)) ⊕ (W_{j-13} <<< 7) ⊕ W_{j-6}`。 -/
def expandW (w16 : Vector Word 16) : Array Word :=
  go 52 (w16.toList.toArray)   -- 共补算 52 个字：W_16 … W_67
where
  go : Nat → Array Word → Array Word
    | 0, w => w
    | r+1, w =>
      let j := 68 - (r+1)      -- 剩 r+1 个时，下一个要算的下标是 68 − (r+1)
      let next := P1 (w[j-16]! ^^^ w[j-9]! ^^^ rotl w[j-3]! 15)
                  ^^^ rotl w[j-13]! 7 ^^^ w[j-6]!
      go r (w.push next)

/-- W'_j = W_j ⊕ W_{j+4}（j = 0,…,63），md 附录 A 的 W' 表。 -/
def wpOf (w : Array Word) : Array Word :=
  ((List.range 64).map fun j => w[j]! ^^^ w[j+4]!).toArray

/-- §5.3.3 压缩后的八字状态。 -/
abbrev State := Word × Word × Word × Word × Word × Word × Word × Word

/-- §5.3.3：压缩函数 CF，共 64 轮。每轮：
    SS1 = ((A<<<12) + E + (T_j <<< (j mod 32))) <<< 7；
    SS2 = SS1 ⊕ (A<<<12)；
    TT1 = FF_j(A,B,C) + D + SS2 + W'_j；
    TT2 = GG_j(E,F,G) + H + SS1 + W_j；
    A←TT1, B←A, C←B<<<9, D←C, E←P0(TT2), F←E, G←F<<<19, H←G。
    departure 1：SS1/SS2/TT1/TT2 公式在源 md 第 6→7 页交界丢失，按附录 A
    逐轮中间值表还原（"abc" 的 64 轮 A…H 逐位一致，见学习日志）。 -/
def CF (V : Vector Word 8) (w wp : Array Word) : Vector Word 8 :=
  let s := V.toList.toArray
  go 64 (s[0]!, s[1]!, s[2]!, s[3]!, s[4]!, s[5]!, s[6]!, s[7]!)
where
  go : Nat → State → State
    | 0, s => s
    | r+1, (a, b, c, d, e, f, g, h) =>
      let j := 64 - (r+1)
      let ss1 := rotl (rotl a 12 + e + rotl (Tj j) (j % 32)) 7
      let ss2 := ss1 ^^^ rotl a 12
      let tt1 := ff j a b c + d + ss2 + wp[j]!
      let tt2 := gg j e f g + h + ss1 + w[j]!
      go r (tt1, a, rotl b 9, c, P0 tt2, e, rotl f 19, g)

/-- §5.3.1 迭代：对填充后的消息按 512 位分组顺序压缩，共 n = m'/64 块。 -/
def compress (V : Vector Word 8) (bs : Bytes) (n : Nat) : Vector Word 8 :=
  go n n V
where
  go : Nat → Nat → Vector Word 8 → Vector Word 8
    | 0, _, v => v
    | r+1, total, v =>
      let off := (total - (r+1)) * 64
      let w := expandW (blockWords bs off)
      go r total (CF v w (wpOf w))

/-- §5.4：杂凑值 = 压缩结果 V⁽ⁿ⁾，字大端转 32 字节。 -/
def ofWordsBE (ws : Vector Word 8) : Vector Byte 32 :=
  .ofFn fun i =>
    let w := ws[i.val / 4]'(by have := i.isLt; omega)
    (((w >>> (24 - 8 * (i.val % 4))) &&& 0xFF).toNat : Byte)

/-- §5.1：SM3 杂凑（填充 → 迭代压缩 → 输出）。 -/
def sm3 (m : Bytes) : Vector Byte 32 :=
  let padded := pad m
  ofWordsBE (compress ⟨IV, rfl⟩ padded (padded.length / 64))

end Gmt0004

