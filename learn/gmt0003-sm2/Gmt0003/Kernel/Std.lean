import Gmt0003.Kernel.Params

/-! # SM2 标准曲线 × KatVectors.java（送检材料附录2）的内核验证 -/

namespace Gmt0003.Kernel

open Gmt0003 Standards

set_option maxRecDepth 4096
set_option maxHeartbeats 4000000

/-- Part 2 §5.3：私钥 dA · G = PA（密钥对一致性）。 -/
theorem kat_pubkey :
    curve.mul 0x62E6B577DE8C23B338BD684CE7DE6B7F0850BE87AB0876C79D1C151C7AECBEDC Gp = PAstd := by
  native_decide

end Gmt0003.Kernel
