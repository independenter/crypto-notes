-- 学习实验：跑 GM/T 0002-2012 附录 A 的向量，看 SM4 转写的实际输出。
-- 依赖由 lakefile.toml 的 [[require]] 引入 notes/000014-standards/lean；
-- 运行：先 lake build（跨文件要从 .olean 加载），再 lake env lean Main.lean。

import Gmt0002.Fast
import Gmt0002.Kernel

open Gmt0002
open Standards

/-- 单字节格式化为两位大写十六进制，用于打印向量。 -/
def hexByte (b : Byte) : String :=
  let digits := Nat.toDigits 16 b.toNat
  let s := String.ofList (digits.map Char.toUpper)
  if s.length < 2 then "0" ++ s else s

def bytesHex (bs : Vector Byte 16) : String :=
  String.intercalate " " (bs.toList.map hexByte)

def key0 : Vector Byte 16 :=
  #v[0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF,
     0xFE, 0xDC, 0xBA, 0x98, 0x76, 0x54, 0x32, 0x10]

def text0 : Vector Byte 16 := key0

-- A.1 输出密文（期望：68 1E DF 34 D2 06 96 5E 86 B3 E9 4F 53 6E 42 46）
#eval "A.1 加密 = " ++ bytesHex (sm4Encrypt key0 text0)
-- 解密回代应恢复明文
#eval "A.1 解密 = " ++ bytesHex (sm4Decrypt key0 (sm4Encrypt key0 text0))
#eval "回代一致: " ++ toString ((sm4Decrypt key0 (sm4Encrypt key0 text0)).toList == text0.toList)
-- A.1 的轮密钥前 4 个（期望 F12186F9 41662B61 5A6AB19A 7BA92077）
#eval "rk[0..3] = " ++
  String.intercalate " "
    ((keyExpansion (toWords key0)).toList.take 4
      |>.map (fun (w : Word) =>
        String.ofList ((Nat.toDigits 16 w.toNat).map Char.toUpper)))
-- Kernel 定理清单（编译期全部通过 = 内核已验证附录 A）
#check @Gmt0002.Kernel.keyExpansion_matches_A1
#check @Gmt0002.Kernel.encrypt_matches_A1
#check @Gmt0002.Kernel.decrypt_matches_A1
#check @Gmt0002.Kernel.ck_matches_text
#check @Gmt0002.Kernel.sm4Encrypt_matches_A1
