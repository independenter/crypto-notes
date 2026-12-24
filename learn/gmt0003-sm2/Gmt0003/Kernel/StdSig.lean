import Gmt0003.Kernel.Params

/-! # KatVectors 签名验签向量（覆盖 §7.1 的 B1/B2/B5–B7） -/

namespace Gmt0003.Kernel

open Gmt0003 Standards

set_option maxRecDepth 4096
set_option maxHeartbeats 4000000

theorem kat_sig :
    verifyStd
      0x19A199CA74EBA7E55F54210BC74FF264ADDAEF19C0CA14DA62FC08269BE66BB2
      0xE5D7447152409FD352E59198DCF84450DE0C621A41C117F115B1A5A5453AD3C7
      0xDCA1360581DD0928DDACE49624993737C8C674223DC14C114E7031C5EEAEB9F4
      PAstd = true := by
  native_decide

end Gmt0003.Kernel
