import Gmt0044.Kernel.Params

/-!
# SM9 密码杂凑 H1 与密钥生成链的整数部分锚点（decide + kernel）

对应 Python selftest 的 S02 / S03（H1 方向）/ S07b / S14 / S15（整数部分）：
- h1 = H1(IDA ∥ hid)：前缀 0x01、ct 4 字节大端、两次 SM3 拼接左截 320 比特、
  (Ha mod (N−1)) + 1 —— 附录 A（Alice, 0x01）与附录 D（Bob, 0x03）双锚点；
- t1 = H1 + ks（0044.2 §5.3）/ t1 = H1 + ke（0044.4 §5.3）；
- t2·t1 ≡ ks（0044.2 §5.3）/ t2·t1 ≡ ke（0044.4 §5.3）
  （t2 是锚点值，用一次乘法回验 t1⁻¹，避免内核里做 256 位模幂）。
-/

namespace Gmt0044.Kernel

open Gmt0044

/-- S02：附录 A 的 h1 = H1(IDA ∥ hid, N)。 -/
theorem h1Sig_matches : H1 idaSig = h1SigVal := by
  decide +kernel

/-- S14：附录 D 的 h1 = H1(IDB ∥ hid, N)。 -/
theorem h1Enc_matches : H1 idbEnc = h1EncVal := by
  decide +kernel

/-- S07b：t1 = (H1(IDA∥hid) + ks) mod N（0044.2 §5.3）。 -/
theorem t1Sig_matches : (H1 idaSig + ksSig) % N = t1SigVal := by
  decide +kernel

/-- S07b（反向）：t2 · t1 ≡ ks (mod N)，即 t2 = ks·t1⁻¹（0044.2 §5.3）。 -/
theorem t2Sig_matches : t2SigVal * t1SigVal % N = ksSig % N := by
  decide +kernel

/-- S15（整数部分）：t1 = (H1(IDB∥hid) + ke) mod N（0044.4 §5.3）。 -/
theorem t1Enc_matches : (H1 idbEnc + keEnc) % N = t1EncVal := by
  decide +kernel

/-- S15（反向）：t2 · t1 ≡ ke (mod N)，即 t2 = ke·t1⁻¹（0044.4 §5.3）。 -/
theorem t2Enc_matches : t2EncVal * t1EncVal % N = keEnc % N := by
  decide +kernel

end Gmt0044.Kernel
