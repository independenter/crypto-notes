import Gmt0044.Kernel.Curve
import Gmt0044.Kernel.Hash
import Gmt0044.Kernel.DSA
import Gmt0044.Kernel.PPub
import Gmt0044.Kernel.PC
import Gmt0044.Kernel.QB
import Gmt0044.Kernel.DeB

/-!
# SM9 KAT 的内核验证（汇总入口）

两条主密钥链、七个锚点：
- 附录 A（签名，0044.2 §5.3 + §7.1 B5–B6 无配对部分）：
  h1Sig / t1Sig / t2Sig / dsA / Ppub-s / P；
- 附录 D（加密，0044.4 §5.3 + §7.1.1 A1）：
  h1Enc / t1Enc / t2Enc / deB / QB；
- 参数与塔自洽（Curve.lean）：q(t)、N(t)、tr、N | Φ₁₂(q)、P1/P2 落曲线、w¹² = −2。

轻量断言（SM3/H1、取模、落曲线、塔自检）用 `decide +kernel`；
256 位点乘锚点用 `native_decide`（诚实记录见 DSA.lean 文件头，无 `sorry`），
每条大点乘独占一个 Lean 进程。

**配对 e() 未复现的诚实声明**：第5部分示例的配对值 g 在本工作区 Python
参考实现穷举全部合法配对构造下均未命中（见 ref/NOTES.md §三.1），本工作区
不转写配对（0044.1 附录 B omitted），依赖配对的签名/加密步骤随之 omitted。
-/
