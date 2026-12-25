import Gmt0044.Kernel.PC

/-! # 附录 D / 0044.4 §7.1.1 A1：QB = [h1]P1 + Ppub-e（native_decide，见 DSA.lean 说明） -/

namespace Gmt0044.Kernel

open Gmt0044

/-- S15c：QB = [h1]P1 + Ppub-e（加密 A1）。 -/
theorem qb_matches :
    g1Add (g1Mul (some P1) h1EncVal) ppubEVal = qbVal := by
  native_decide

end Gmt0044.Kernel
