import Gmt0003.Kernel.Params

/-! # 附录 A 子步骤锚点：[t]P_A 与 t = (r+s) mod n（单条点乘独占一个进程） -/

namespace Gmt0003.Kernel

open Gmt0003 Standards

set_option maxRecDepth 4096
set_option maxHeartbeats 4000000

theorem t_matches_A2 : (rA2 + sA2) % NA2 = tA2 := by
  decide +kernel

theorem tPA_matches_A2 : curveA2.mul tA2 PAA2 = tPAA2 := by
  native_decide

end Gmt0003.Kernel
