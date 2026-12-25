import Gmt0044.Kernel.QB

/-! # 附录 D / 0044.4 §5.3：deB = [t2]P2（G2 点乘；native_decide，见 DSA.lean 说明） -/

namespace Gmt0044.Kernel

open Gmt0044

/-- S15b：deB = [t2]P2（用户加密私钥，G2 元素）。 -/
theorem deB_matches : g2Mul (some P2) t2EncVal = deBVal := by
  native_decide

end Gmt0044.Kernel
