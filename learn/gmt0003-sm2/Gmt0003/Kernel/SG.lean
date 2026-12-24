import Gmt0003.Kernel.Params

/-! # 附录 A 子步骤锚点：[s]G（单条点乘独占一个进程） -/

namespace Gmt0003.Kernel

open Gmt0003 Standards

set_option maxRecDepth 4096
set_option maxHeartbeats 4000000

theorem sG_matches_A2 : curveA2.mul sA2 GA2 = sGA2 := by
  native_decide

end Gmt0003.Kernel
