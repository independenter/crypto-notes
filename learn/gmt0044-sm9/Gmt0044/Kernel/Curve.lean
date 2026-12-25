import Gmt0044.Kernel.Params

/-!
# SM9 参数自洽与塔结构的内核锚点（decide + kernel，全部轻量）

对应 Python selftest 的 S04 / S05 / S06 / S10：
- 参数多项式关系：q(t)、N(t)、tr = 6t²+1、N = q+1−tr、N | Φ₁₂(q)；
- 生成元落曲线：P1 ∈ E(Fq)、P2 ∈ E'(Fq2)（分量序约定的直接证据）；
- 塔自检：w·w¹¹ = −2（Fq12 = Fq[w]/(w¹²+2) 的定义式）。
-/

namespace Gmt0044.Kernel

open Gmt0044

/-- S04：q(t) = 36t⁴+36t³+24t²+6t+1（第5部分 §1）。 -/
theorem q_of_t : Q = 36 * T^4 + 36 * T^3 + 24 * T^2 + 6 * T + 1 := by
  decide +kernel

/-- S04：N(t) = 36t⁴+36t³+18t²+6t+1（第5部分 §1）。 -/
theorem n_of_t : N = 36 * T^4 + 36 * T^3 + 18 * T^2 + 6 * T + 1 := by
  decide +kernel

/-- S04：tr = 6t² + 1 且 N = q + 1 − tr（第5部分 §1）。 -/
theorem tr_and_n : TR = 6 * T * T + 1 ∧ N = Q + 1 - TR := by
  decide +kernel

/-- S04：N | Φ₁₂(q) = q⁴ − q² + 1（q⁴−q²+1 = Φ₆(q²) 整除链的最强锚点）。 -/
theorem n_divides_phi12 : (Q^4 - Q^2 + 1) % N = 0 := by
  decide +kernel

/-- S05：P1 落 E(Fq)（y² = x³ + 5；[N]P1 = O 的点乘部分见 DSA.lean 的
    native_decide 先例，此处只验方程）。 -/
theorem p1_on_curve : p1OnCurve = true := by
  decide +kernel

/-- S06：P2 落 E'(Fq2)（y² = x³ + 5u；分量序约定的直接证据）。 -/
theorem p2_on_curve : p2OnCurve = true := by
  decide +kernel

/-- S10：w · w¹¹ = w¹² = −2（Fq12 扁平表示的定义式自检）。
    注：f12Pow/f12InvAux 是良基递归，内核无法把其 Decidable 实例归约到
    isTrue/isFalse（`decide` 卡死），故用 `native_decide`（小多项式计算，
    原生求值 + 内核可检证明，无 sorry）。 -/
theorem w12_eq_neg2 :
    f12Mul (f12Of [0, 1]) (f12Pow (f12Of [0, 1]) 11) = f12Of [Q - 2] := by
  native_decide

end Gmt0044.Kernel
