import Gmt0044.Kernel.DSA

/-! # 附录 A：Ppub-s = [ks]P2（0044.2 §5.3，G2 扭曲线点乘；native_decide，见 DSA.lean 说明） -/

namespace Gmt0044.Kernel

open Gmt0044

/-- S07a：Ppub-s = [ks]P2（也是印刷残串 ks 整数值的恢复依据）。 -/
theorem ppubS_matches : g2Mul (some P2) ksSig = ppubSVal := by
  native_decide

end Gmt0044.Kernel
