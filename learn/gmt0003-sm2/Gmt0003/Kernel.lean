import Gmt0003.Kernel.Params
import Gmt0003.Kernel.Std
import Gmt0003.Kernel.StdSig
import Gmt0003.Kernel.StdDec
import Gmt0003.Kernel.SG
import Gmt0003.Kernel.TPA
import Gmt0003.Kernel.Add
import Gmt0003.Kernel.A2
import Gmt0003.Kernel.ZaA2

/-!
# SM2 KAT 的内核验证（汇总入口）

两条曲线、两个证据源：
- 标准曲线（GMT 0003.5 §5 参数）× KatVectors.java（送检材料附录2）：`kat_pubkey` / `kat_sig` / `kat_dec`；
- 测试曲线（GMT 0003.2 附录 A）× 标准自带示例：`kat_sig_A2` / `za_matches_A2`。

每条大点乘定理独占一个 Lean 进程。

**关于 `native_decide` 的诚实记录**：256 位 `Weierstrass.mul`（`iterate` 平方-乘）嵌套
`GF.pow`（费马逆元）的 `decide +kernel` 归约证明项在本机约需 20 GB 以上内存，实测
`std::bad_alloc` / `INTERNAL PANIC: out of memory`。因此涉及点乘的五条锚点定理用
`native_decide`（Lean 原生编译求值 + `ofReduceBool` 内核可检证明，不含 `sorry`），
轻量的 SM3 填充/KDF、取模、以及借助 `[s]G`/`[t]P_A` 锚点消去点乘后的验签收尾仍用
`decide +kernel`。全部锚点另经 `ref/sm2_ref.py` 与标准附录 A 独立复核。
-/
