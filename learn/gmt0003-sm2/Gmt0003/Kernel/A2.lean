import Gmt0003.Kernel.Params
import Gmt0003.Kernel.SG
import Gmt0003.Kernel.TPA
import Gmt0003.Kernel.Add

/-! # 附录 A（proved）：签名验签全链命中

`SG` / `TPA` / `Add` 分别以 000014 式子步骤锚点核验 `[s]G`、`[t]P_A`、`[s]G+[t]P_A=[k]G`；
本条把 `verify` 完整跑一遍（含范围检查与 B5–B7），同样以原生归约给出内核可检证明。
-/

namespace Gmt0003.Kernel

open Gmt0003 Standards

set_option maxRecDepth 4096

theorem kat_sig_A2 : verify curveA2 NA2 GA2 PAA2 eA2Val rA2 sA2 = true := by
  native_decide

end Gmt0003.Kernel
