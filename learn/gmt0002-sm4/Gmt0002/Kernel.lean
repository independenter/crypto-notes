import Gmt0002.Fast

/-!
# GM/T 0002-2012 附录 A 公开向量的内核验证

仿 notes/000014-standards 的 `DOC/Kernel.lean`：用 `decide +kernel` 让 Lean **内核**
对附录 A 向量逐位求值（不经编译器、不受任何 csimp 影响），即 000014 所说的
「Kernel 在内核里验证公开向量」的最小复刻。

证据意义：S 盒（含 departure 1 的两处取值）、T/T'、F、密钥扩展（含 departure 3 的
mod 256）与加密/解密（含 departure 2 的反序）全部被 A.1 向量串起来验证；
任何一处取错，`keyExpansion_matches_A1` / `encrypt_matches_A1` 就会失败——
这正是条款表 kind=proved 的含义。
-/

namespace Gmt0002.Kernel

open Gmt0002 Standards

/-- A.1 输入密钥（也即明文）：01 23 45 67 89 AB CD EF FE DC BA 98 76 54 32 10。 -/
def key0 : Vector Word 4 := #v[0x01234567, 0x89ABCDEF, 0xFEDCBA98, 0x76543210]

def text0 : Vector Word 4 := key0

/-- A.1 输出密文：68 1E DF 34 D2 06 96 5E 86 B3 E9 4F 53 6E 42 46。 -/
def cipher0 : Vector Word 4 := #v[0x681EDF34, 0xD206965E, 0x86B3E94F, 0x536E4246]

set_option maxRecDepth 4096 in
/-- A.1 轮密钥全表（32 个，逐项摘自原文）。 -/
def rkExpected : Vector Word 32 := #v[
  0xF12186F9, 0x41662B61, 0x5A6AB19A, 0x7BA92077, 0x367360F4, 0x776A0C61, 0xB6BB89B3, 0x24763151,
  0xA520307C, 0xB7584DBD, 0xC30753ED, 0x7EE55B57, 0x6988608C, 0x30D895B7, 0x44BA14AF, 0x104495A1,
  0xD120B428, 0x73B55FA3, 0xCC874966, 0x92244439, 0xE89E641F, 0x98CA015A, 0xC7159060, 0x99E1FD2E,
  0xB79BD80C, 0x1D2115B0, 0x0E228AEB, 0xF1780C81, 0x428D3654, 0x62293496, 0x01CF72E5, 0x9124A012]

/-- A.1（proved）：密钥扩展的 32 个轮密钥与原文逐项一致。 -/
theorem keyExpansion_matches_A1 : keyExpansion key0 = rkExpected := by
  decide +kernel

/-- A.1（proved）：加密输出与原文密文一致。 -/
theorem encrypt_matches_A1 : encrypt key0 text0 = cipher0 := by
  decide +kernel

/-- A.1（proved）：解密（逆序轮密钥）恢复明文。 -/
theorem decrypt_matches_A1 : decrypt key0 cipher0 = text0 := by
  decide +kernel

set_option maxRecDepth 4096 in
/-- §7.3(3)：原文给出的 32 个 CK 具体值。 -/
def ckText : Vector Word 32 := #v[
  0x00070E15, 0x1C232A31, 0x383F464D, 0x545B6269, 0x70777E85, 0x8C939AA1, 0xA8AFB6BD, 0xC4CBD2D9,
  0xE0E7EEF5, 0xFC030A11, 0x181F262D, 0x343B4249, 0x50575E65, 0x6C737A81, 0x888F969D, 0xA4ABB2B9,
  0xC0C7CED5, 0xDCE3EAF1, 0xF8FF060D, 0x141B2229, 0x30373E45, 0x4C535A61, 0x686F767D, 0x848B9299,
  0xA0A7AEB5, 0xBCC3CAD1, 0xD8DFE6ED, 0xF4FB0209, 0x10171E25, 0x2C333A41, 0x484F565D, 0x646B7279]

/-- departure 3（proved）：CK 公式按 mod 256 生成与原文具体值逐项一致；
    若按原文印的 mod 356 则此定理不成立（可在 Gmt0002.lean 改回 356 体验编译失败）。 -/
theorem ck_matches_text : CK = ckText := by
  decide +kernel

/-- A.1（字节接口，proved）：16 字节接口同样命中原文密文。 -/
theorem sm4Encrypt_matches_A1 :
    sm4Encrypt
      #v[0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF,
         0xFE, 0xDC, 0xBA, 0x98, 0x76, 0x54, 0x32, 0x10]
      #v[0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF,
         0xFE, 0xDC, 0xBA, 0x98, 0x76, 0x54, 0x32, 0x10]
    = #v[0x68, 0x1E, 0xDF, 0x34, 0xD2, 0x06, 0x96, 0x5E,
         0x86, 0xB3, 0xE9, 0x4F, 0x53, 0x6E, 0x42, 0x46] := by
  decide +kernel

/-- 独立来源交叉验证（KatVectors.java，送检材料附录2 的 SM4 ECB 行）：
    key 95F28D12… → cipher 5ED05EC9…，与 GB/T 32907 附录 A 同为 SM4-ECB，
    但来自完全不同的机构与参数——两条向量同时命中才算强的证据。 -/
theorem sm4_matches_KAT :
    sm4Encrypt
      #v[0x95, 0xF2, 0x8D, 0x12, 0x31, 0xBB, 0x9E, 0xE5,
         0xF0, 0x1D, 0xDF, 0x2E, 0x31, 0x48, 0xCF, 0x41]
      #v[0x86, 0xD8, 0xB2, 0x27, 0x69, 0xB1, 0xE2, 0xA0,
         0x2A, 0x2E, 0x66, 0x64, 0x2C, 0x7C, 0xC5, 0xAE]
    = #v[0x5E, 0xD0, 0x5E, 0xC9, 0xEE, 0xDE, 0x04, 0x1D,
         0xFB, 0x1C, 0x9F, 0xAA, 0x04, 0x87, 0x2C, 0x18] := by
  decide +kernel

/-! A.2（omitted）：「固定密钥反复加密 1,000,000 次」示例不转写——
    单次内核求值可过，但百万次迭代的 decide 内核代价过高，超出学习工作区需要。
    记入 clauses.tsv 的 omitted 行；后续可在 Main.lean 里用 #eval 按次循环近似核对。 -/

end Gmt0002.Kernel
