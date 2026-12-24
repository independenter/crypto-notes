-- 学习实验：跑 GM/T 0004-2012 的向量，看 SM3 转写的实际输出。
-- 运行：先 lake build，再 lake env lean Main.lean。

import Gmt0004.Fast
import Gmt0004.Kernel

open Gmt0004 Standards

/-- 字节格式化为两位大写十六进制。 -/
def hexByte (b : Byte) : String :=
  let digits := Nat.toDigits 16 b.toNat
  let s := String.ofList (digits.map Char.toUpper)
  if s.length < 2 then "0" ++ s else s

def bytesHex (bs : Vector Byte 32) : String :=
  String.intercalate " " (bs.toList.map hexByte)

#eval "SM3(\"abc\")        = " ++ bytesHex (sm3 [0x61, 0x62, 0x63])
#eval "SM3(附录2 自检消息) = " ++
  bytesHex (sm3 [0x80, 0x88, 0xC9, 0x6C, 0xFF, 0xC3, 0x2D, 0x3F, 0xC8, 0xE2,
                 0xA3, 0xA6, 0x7A, 0x58, 0xE0, 0x51])
#eval "SM3(abcd × 16)     = " ++
  bytesHex (sm3 (List.replicate 16 [0x61, 0x62, 0x63, 0x64]).flatten)

-- Kernel 定理清单（编译期全部通过 = 内核已验证三条向量）
#check @Gmt0004.Kernel.sm3_matches_A1
#check @Gmt0004.Kernel.sm3_matches_KAT
#check @Gmt0004.Kernel.sm3_matches_A2
-- Fast 孪生的 @[csimp] 连接（编译后由 UInt32 版替换主定义）
#check @Gmt0004.Fast.CF_eq
#check @Gmt0004.Fast.compress_eq
