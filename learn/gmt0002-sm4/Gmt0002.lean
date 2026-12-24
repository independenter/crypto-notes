import Standards.Basic

/-!
# GM/T 0002-2012 SM4 分组密码算法：逐条转写（学习工作区）

对照原文：`D:\workspace\GM-Standards\output_gmt\GMT 0002-2012 SM4分组密码算法.md`
（GB/T 32907-2016 为其升级国标，departure 处参考）。

风格对齐 notes/000014-standards：注释里的 `-- §x.y` 直接对应标准条款编号；
文本含糊或笔误处按 000014 惯例记为 departure（同时见 `Gmt0002/clauses.tsv`）。

已记录的 3 处 departure（均为用附录 A 向量 + Python 参考实现验证过的结论）：
1. §6.2 S 盒：源 md 文件两处 OCR 错——0x16 处 64（应为 04）、0x43 处 EC（应为 FC）。
   本文件采用与 GB/T 32907 / sample-tools C 实现一致的值，Kernel 以附录 A 全量验证。
2. §7.1 反序变换 R：原文 `(X36, X34, X35, X32)` 为笔误——32 轮迭代后只有 X32…X35，
   且附录 A 密文 68 1E DF 34 … 对应 `(X35, X34, X33, X32)`。
3. §7.3(3) CK 公式：原文 `(4i+j)×7 mod 356` 为印刷错误；ck 是字节（Z₂⁸），
   `mod 256` 才与文中给出的 32 个 CK 具体值逐项一致（`Gmt0002.Kernel.ck_matches_text`）。

记号映射（§3）：`⊕` = BitVec 异或 `^^^`；`<<<i` = 32 位循环左移 = `BitVec.rotateLeft x i`。

与 000014 正库一致：定长表与状态用 `Vector` + 下标证明（`bound` tactic / `Fin`），
不用 `Array` 与 `[i]!`。
-/

namespace Gmt0002

open Standards

/-- §2.5：字 = 32 比特组。 -/
abbrev Word := BitVec 32

/-! §6.2(1)：S 盒，固定的 8 比特输入 8 比特输出置换（§2.6）。值取与
GB/T 32907-2016 / sample-tools C 实现一致的表（源 md 有两处 OCR 错，见文件头 departure 1）。 -/
set_option maxRecDepth 4096 in
def SBOX : Vector Byte 256 := #v[
  0xd6,0x90,0xe9,0xfe,0xcc,0xe1,0x3d,0xb7,0x16,0xb6,0x14,0xc2,0x28,0xfb,0x2c,0x05,
  0x2b,0x67,0x9a,0x76,0x2a,0xbe,0x04,0xc3,0xaa,0x44,0x13,0x26,0x49,0x86,0x06,0x99,
  0x9c,0x42,0x50,0xf4,0x91,0xef,0x98,0x7a,0x33,0x54,0x0b,0x43,0xed,0xcf,0xac,0x62,
  0xe4,0xb3,0x1c,0xa9,0xc9,0x08,0xe8,0x95,0x80,0xdf,0x94,0xfa,0x75,0x8f,0x3f,0xa6,
  0x47,0x07,0xa7,0xfc,0xf3,0x73,0x17,0xba,0x83,0x59,0x3c,0x19,0xe6,0x85,0x4f,0xa8,
  0x68,0x6b,0x81,0xb2,0x71,0x64,0xda,0x8b,0xf8,0xeb,0x0f,0x4b,0x70,0x56,0x9d,0x35,
  0x1e,0x24,0x0e,0x5e,0x63,0x58,0xd1,0xa2,0x25,0x22,0x7c,0x3b,0x01,0x21,0x78,0x87,
  0xd4,0x00,0x46,0x57,0x9f,0xd3,0x27,0x52,0x4c,0x36,0x02,0xe7,0xa0,0xc4,0xc8,0x9e,
  0xea,0xbf,0x8a,0xd2,0x40,0xc7,0x38,0xb5,0xa3,0xf7,0xf2,0xce,0xf9,0x61,0x15,0xa1,
  0xe0,0xae,0x5d,0xa4,0x9b,0x34,0x1a,0x55,0xad,0x93,0x32,0x30,0xf5,0x8c,0xb1,0xe3,
  0x1d,0xf6,0xe2,0x2e,0x82,0x66,0xca,0x60,0xc0,0x29,0x23,0xab,0x0d,0x53,0x4e,0x6f,
  0xd5,0xdb,0x37,0x45,0xde,0xfd,0x8e,0x2f,0x03,0xff,0x6a,0x72,0x6d,0x6c,0x5b,0x51,
  0x8d,0x1b,0xaf,0x92,0xbb,0xdd,0xbc,0x7f,0x11,0xd9,0x5c,0x41,0x1f,0x10,0x5a,0xd8,
  0x0a,0xc1,0x31,0x88,0xa5,0xcd,0x7b,0xbd,0x2d,0x74,0xd0,0x12,0xb8,0xe5,0xb4,0xb0,
  0x89,0x69,0x97,0x4a,0x0c,0x96,0x77,0x7e,0x65,0xb9,0xf1,0x09,0xc5,0x6e,0xc6,0x84,
  0x18,0xf0,0x7d,0xec,0x3a,0xdc,0x4d,0x20,0x79,0xee,0x5f,0x3e,0xd7,0xcb,0x39,0x48]

/-- §6.2(1)：S 盒查表，用 `Byte.toFin` 自带范围证明，不依赖 `[i]!`。 -/
def sbox (b : Byte) : Byte := SBOX[b.toFin]

/-- 原文注（§6.2 末）：`Sbox(EF) = 84`，表中第 E 行第 F 列。 -/
theorem sbox_ef : sbox 0xef = 0x84 := by decide +kernel

/-- §6.2(1)：非线性变换 τ，由 4 个并行的 S 盒构成：
    `(b0,b1,b2,b3) = τ(A) = (Sbox(a0), Sbox(a1), Sbox(a2), Sbox(a3))`。 -/
def tau (a : Word) : Word :=
  BitVec.zeroExtend 32 (sbox (a.extractLsb 31 24)) <<< 24 ^^^
  BitVec.zeroExtend 32 (sbox (a.extractLsb 23 16)) <<< 16 ^^^
  BitVec.zeroExtend 32 (sbox (a.extractLsb 15  8)) <<<  8 ^^^
  BitVec.zeroExtend 32 (sbox (a.extractLsb  7  0))

/-- §3 符号 `<<<i`：32 位循环左移 i 位。 -/
def rotl (x : Word) (i : Nat) : Word := BitVec.rotateLeft x i

/-- §6.2(2)：线性变换 L（加密轮用）：
    `C = L(B) = B ⊕ (B<<<2) ⊕ (B<<<10) ⊕ (B<<<18) ⊕ (B<<<24)` -/
def linL (b : Word) : Word :=
  b ^^^ rotl b 2 ^^^ rotl b 10 ^^^ rotl b 18 ^^^ rotl b 24

/-- §6.2：合成置换 T = L ∘ τ。 -/
def T (a : Word) : Word := linL (tau a)

/-- §7.3(1)：密钥扩展用线性变换 L'：`L'(B) = B ⊕ (B<<<13) ⊕ (B<<<23)`。 -/
def linL' (b : Word) : Word := b ^^^ rotl b 13 ^^^ rotl b 23

/-- §7.3(1)：合成置换 T'，把 T 中的线性变换 L 换为 L'。 -/
def T' (a : Word) : Word := linL' (tau a)

/-- §6.1：轮函数 F：
    `F(X0,X1,X2,X3,rk) = X0 ⊕ T(X1 ⊕ X2 ⊕ X3 ⊕ rk)` -/
def F (x0 x1 x2 x3 rk : Word) : Word := x0 ^^^ T (x1 ^^^ x2 ^^^ x3 ^^^ rk)

/-! §5：系统参数 FK（§7.3(2) 给出取值）。 -/
def FK : Vector Word 4 := #v[0xA3B1BAC6, 0x56AA3350, 0x677D9197, 0xB27022DC]

/-- §7.3(3)：CK 单字生成：第 j 字节 `ck_{i,j} = (4i+j)×7 mod 256`。
    departure 3：原文印作 `mod 356`；ck 是字节（Z₂⁸），mod 256 与文中给出的
    32 个 CK 具体值逐项一致（对照定理见 `Gmt0002.Kernel.ck_matches_text`）。 -/
def ckWord (i : Nat) : Word :=
  ((((4 * i + 0) * 7) % 256 : Nat) : Word) <<< 24 ^^^
  ((((4 * i + 1) * 7) % 256 : Nat) : Word) <<< 16 ^^^
  ((((4 * i + 2) * 7) % 256 : Nat) : Word) <<<  8 ^^^
  ((((4 * i + 3) * 7) % 256 : Nat) : Word)

/-- §7.3(3)：固定参数 CK（32 个字，按公式生成）。 -/
def CK : Vector Word 32 := .ofFn fun i => ckWord i.val

/-- 密钥扩展的递归主体：返回逆序累积的轮密钥列表，长度 = `acc.length + r`。 -/
def keyExpansion.go : Nat → Word × Word × Word × Word → List Word → List Word
  | 0, _, acc => acc.reverse
  | r + 1, (k0, k1, k2, k3), acc =>
      let rk := k0 ^^^ T' (k1 ^^^ k2 ^^^ k3 ^^^ CK[31 - r]'(by omega))
      keyExpansion.go r (k1, k2, k3, rk) (rk :: acc)

theorem keyExpansion.go_length (r : Nat) (s : Word × Word × Word × Word) (acc : List Word) :
    (keyExpansion.go r s acc).length = acc.length + r := by
  induction r generalizing s acc with
  | zero => simp [keyExpansion.go]
  | succ r ih => simp [keyExpansion.go, ih, Nat.add_assoc, Nat.add_comm]

/-- §7.3：密钥扩展算法。
    `(K0,K1,K2,K3) = (MK0⊕FK0, MK1⊕FK1, MK2⊕FK2, MK3⊕FK3)`；
    `rk_i = K_{i+4} = K_i ⊕ T'(K_{i+1} ⊕ K_{i+2} ⊕ K_{i+3} ⊕ CK_i)`，i = 0,…,31。
    返回按 0…31 排列的 32 个轮密钥。 -/
def keyExpansion (mk : Vector Word 4) : Vector Word 32 :=
  ⟨(keyExpansion.go 32
    (mk[0] ^^^ FK[0], mk[1] ^^^ FK[1], mk[2] ^^^ FK[2], mk[3] ^^^ FK[3]) []).toArray,
    by simp [keyExpansion.go_length]⟩

/-- §7.1(1)：32 次迭代 `X_{i+4} = F(X_i, X_{i+1}, X_{i+2}, X_{i+3}, rk_i)`。 -/
def rounds (rk : Vector Word 32) : Nat → Word × Word × Word × Word → Word × Word × Word × Word
  | 0, s => s
  | r + 1, (x0, x1, x2, x3) =>
      rounds rk r (x1, x2, x3, F x0 x1 x2 x3 (rk[31 - r]'(by omega)))

/-- §7.1(2)：反序变换 R。departure 2：原文 `(X36, X34, X35, X32)` 为笔误，
    按附录 A 密文解读为 `(X35, X34, X33, X32)`（即迭代后四字倒序）。 -/
def encryptAux (rk : Vector Word 32) (pt : Vector Word 4) : Vector Word 4 :=
  let (y0, y1, y2, y3) := rounds rk 32
    (pt[0], pt[1], pt[2], pt[3])
  #v[y3, y2, y1, y0]

/-- §7.1：加密算法（32 轮迭代 + 反序）。 -/
def encrypt (mk pt : Vector Word 4) : Vector Word 4 :=
  encryptAux (keyExpansion mk) pt

/-- 轮密钥逆序。 -/
def reverseRK (rk : Vector Word 32) : Vector Word 32 :=
  .ofFn fun i => rk[31 - i.val]'(by omega)

/-- §7.2：解密算法——结构与加密相同，轮密钥改用逆序 `(rk31, …, rk0)`。 -/
def decrypt (mk ct : Vector Word 4) : Vector Word 4 :=
  encryptAux (reverseRK (keyExpansion mk)) ct

/-- §4/§7：16 字节分组 ↔ 4 个字。字节序按附录 A 示例解释为大端
    （departure：正文未明说字节与字的排列，A.1 明文 01 23 45 67 → X0=0x01234567）。 -/
def toWords (bs : Vector Byte 16) : Vector Word 4 :=
  .ofFn fun i =>
    (((bs[4 * i.val]'(by have := i.isLt; omega)).toNat : Word) <<< 24) ^^^
    (((bs[4 * i.val + 1]'(by have := i.isLt; omega)).toNat : Word) <<< 16) ^^^
    (((bs[4 * i.val + 2]'(by have := i.isLt; omega)).toNat : Word) <<< 8) ^^^
    (((bs[4 * i.val + 3]'(by have := i.isLt; omega)).toNat : Word))

/-- 字 → 16 字节（大端，`toWords` 的逆）。 -/
def ofWords (ws : Vector Word 4) : Vector Byte 16 :=
  .ofFn fun i =>
    let w := ws[i.val / 4]'(by have := i.isLt; omega)
    (((w >>> (24 - 8 * (i.val % 4))) &&& 0xFF).toNat : Byte)

/-- §7.1（字节接口）：对 16 字节明文加密。 -/
def sm4Encrypt (key pt : Vector Byte 16) : Vector Byte 16 :=
  ofWords (encrypt (toWords key) (toWords pt))

/-- §7.2（字节接口）：对 16 字节密文解密。 -/
def sm4Decrypt (key ct : Vector Byte 16) : Vector Byte 16 :=
  ofWords (decrypt (toWords key) (toWords ct))

end Gmt0002
