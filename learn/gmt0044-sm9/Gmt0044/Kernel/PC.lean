import Gmt0044.Kernel.PPub

/-! # 附录 A / 0044.2 §7.1 B6：P = [h1]P2 + Ppub-s（native_decide，见 DSA.lean 说明）

h1 取锚点常量 h1SigVal（其与 H1 计算的一致性已在 Hash.lean 以 decide + kernel 证明）。 -/

namespace Gmt0044.Kernel

open Gmt0044

/-- S07d：P = [h1]P2 + Ppub-s（验签 B6 的不依赖配对部分）。 -/
theorem p_matches :
    g2Add (g2Mul (some P2) h1SigVal) ppubSVal = pVal := by
  native_decide

end Gmt0044.Kernel
