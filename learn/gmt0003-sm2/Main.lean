-- 学习实验：跑 SM2 的 KAT。
-- 运行：先 lake build，再 lake env lean Main.lean。

import Gmt0003
import Gmt0003.Kernel

open Gmt0003 Standards

#eval "KatVectors 验签 = " ++ toString (verifyStd
  0x19A199CA74EBA7E55F54210BC74FF264ADDAEF19C0CA14DA62FC08269BE66BB2
  0xE5D7447152409FD352E59198DCF84450DE0C621A41C117F115B1A5A5453AD3C7
  0xDCA1360581DD0928DDACE49624993737C8C674223DC14C114E7031C5EEAEB9F4
  Gmt0003.Kernel.PAstd)
#eval "附录A ZA[0..3] = " ++
  toString ((Gmt0003.Kernel.ZAA2.take 4).map (fun b => (b.toNat : Nat)))
#eval "附录A 验签   = " ++ toString (Gmt0003.Kernel.eA2 != 0 &&
  (verify Gmt0003.Kernel.curveA2 Gmt0003.Kernel.NA2 Gmt0003.Kernel.GA2
    Gmt0003.Kernel.PAA2 Gmt0003.Kernel.eA2
    0x40F1EC59F793D9F49E09DCEF49130D4194F79FB1EED2CAA55BACDB49C4E755D1
    0x6FC6DAC32C5D5CF10C77DFB20F7C2EB667A457872FB09EC56327A67EC7DEEBE7))

-- Kernel 定理清单（编译期全部通过 = 内核已验证全部 KAT）
#check @Gmt0003.Kernel.kat_pubkey
#check @Gmt0003.Kernel.kat_sig
#check @Gmt0003.Kernel.kat_dec
#check @Gmt0003.Kernel.kat_sig_A2
#check @Gmt0003.Kernel.za_matches_A2
-- 附录 A 子步骤锚点（[s]G、[t]P_A、[s]G+[t]P_A=[k]G、e′）
#check @Gmt0003.Kernel.eA2_matches_A2
#check @Gmt0003.Kernel.sG_matches_A2
#check @Gmt0003.Kernel.tPA_matches_A2
#check @Gmt0003.Kernel.add_matches_A2
