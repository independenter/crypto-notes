import Gmt0044.Kernel.Hash

/-! # 附录 A：dsA = [t2]P1（0044.2 §5.3，G1 256 位点乘）

**关于 native_decide 的诚实记录**（先例见 learn/gmt0003-sm2/Gmt0044 同类工作区）：
256 位点乘嵌套费马模逆（每步一次 256 位模幂）的 `decide +kernel` 证明项内存
开销过大（gmt0003-sm2 实测超 20 GB），本工作区涉及点乘的锚点定理一律用
`native_decide`（原生编译求值 + `ofReduceBool` 内核可检证明，不含 `sorry`），
且每条大点乘独占一个 Lean 进程。全部锚点另经 `ref/sm9_ref.py` 独立复核。 -/

namespace Gmt0044.Kernel

open Gmt0044

/-- S07c：dsA = [t2]P1（0044.2 §5.3 用户签名私钥）。 -/
theorem dsA_matches : g1Mul (some P1) t2SigVal = dsAVal := by
  native_decide

end Gmt0044.Kernel
