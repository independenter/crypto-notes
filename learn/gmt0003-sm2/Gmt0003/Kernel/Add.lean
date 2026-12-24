import Gmt0003.Kernel.Params

/-! # 附录 A 子步骤锚点：[s]G + [t]P_A = [k]G（单次点加含一次域逆元） -/

namespace Gmt0003.Kernel

open Gmt0003 Standards

set_option maxRecDepth 4096

theorem add_matches_A2 : curveA2.add sGA2 tPAA2 = kGA2 := by
  native_decide

end Gmt0003.Kernel
