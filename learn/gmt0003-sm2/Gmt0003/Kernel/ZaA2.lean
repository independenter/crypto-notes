import Gmt0003.Kernel.Params

/-! # 附录 A（proved）：Z_A 逐位命中（§5.4? Part 1 的用户标识杂凑流程） -/

namespace Gmt0003.Kernel

open Gmt0003 Standards

set_option maxRecDepth 4096
set_option maxHeartbeats 4000000

theorem za_matches_A2 :
    (ZAA2.map (fun b => (b.toNat : Nat))).take 8
      = [0xf4, 0xa3, 0x84, 0x89, 0xe3, 0x2b, 0x45, 0xb6] := by
  decide +kernel

end Gmt0003.Kernel
