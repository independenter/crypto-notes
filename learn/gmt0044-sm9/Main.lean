-- 学习实验：跑 SM9 的 KAT 锚点。
-- 运行：先 lake build，再 lake env lean Main.lean。

import Gmt0044
import Gmt0044.Kernel

open Gmt0044 Gmt0044.Kernel

-- 十六进制打印（64 位定宽，即两个 32 字节坐标）
def hexDigit (d : Nat) : Char :=
  if d < 10 then Char.ofNat (48 + d) else Char.ofNat (87 + d)

def hex64Aux : Nat → Nat → String
  | _, 0 => ""
  | n, k + 1 => hex64Aux (n / 16) k ++ String.singleton (hexDigit (n % 16))

def hex64 (n : Nat) : String := hex64Aux n 64

#eval "h1Sig (Lean H1 计算) = " ++ hex64 h1SigVal
#eval "dsA.x              = " ++ hex64 (dsAVal.getD (0, 0)).1
#eval "dsA.y              = " ++ hex64 (dsAVal.getD (0, 0)).2
#eval "deB.x 高维          = " ++ hex64 ((deBVal.getD ((0, 0), (0, 0))).1).1
#eval "deB.x 常数          = " ++ hex64 ((deBVal.getD ((0, 0), (0, 0))).1).2

-- Kernel 定理清单（编译期全部通过 = 内核已验证全部锚点）
#check @Gmt0044.Kernel.q_of_t
#check @Gmt0044.Kernel.n_of_t
#check @Gmt0044.Kernel.tr_and_n
#check @Gmt0044.Kernel.n_divides_phi12
#check @Gmt0044.Kernel.p1_on_curve
#check @Gmt0044.Kernel.p2_on_curve
#check @Gmt0044.Kernel.w12_eq_neg2
#check @Gmt0044.Kernel.h1Sig_matches
#check @Gmt0044.Kernel.h1Enc_matches
#check @Gmt0044.Kernel.t1Sig_matches
#check @Gmt0044.Kernel.t2Sig_matches
#check @Gmt0044.Kernel.t1Enc_matches
#check @Gmt0044.Kernel.t2Enc_matches
#check @Gmt0044.Kernel.dsA_matches
#check @Gmt0044.Kernel.ppubS_matches
#check @Gmt0044.Kernel.p_matches
#check @Gmt0044.Kernel.qb_matches
#check @Gmt0044.Kernel.deB_matches
