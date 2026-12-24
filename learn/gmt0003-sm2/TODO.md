# gmt0003-sm2 学习 TODO

起点：2026-12-24，MVP 工作区建成（Part 5 参数 + Part 1 域曲线经正库抽象 + Part 2 §7.1 验签 + Part 4 §7.1 解密）。

## 基础（待勾选复核）

- [ ] `lake build` 通过，Kernel 五条定理验证成功
- [ ] 通读 clauses.tsv：md 参数区 5 处 OCR 错的编目与锁定方法（曲线方程 + n·G=O + 双 KAT）
- [ ] 体会「加速孪生」：模逆与点乘全走正库 `GF p` / `Weierstrass`（已证明），对比学习日志里 Python 版的自写 Nat 实现

## 进阶练习

- [ ] **补加密方向 KAT**：GMT 0003.4 附录 A 有带随机数 k 的完整加密示例，转写 §6 加密算法并验证（含 C1 生成、KDF、C3）
- [ ] **签名方向**：用附录 A 的 k 转写 §6.1 签名生成算法（ZA → e → r、s 计算）
- [ ] **ZA 流程**：把 kat_sig_A2 的 B3/B4（ZA ∥ M′ 杂凑）从「向量预置 e′」升级为完整计算
- [ ] **慢/快对照**：写一份自研 Nat+mod 的点乘实现，与正库 `Weierstrass.mul`（iterate 平方-乘）做 `@[csimp]` 式对照练习
- [ ] Part 3 密钥交换协议转写（无 KAT，需自造测试）

## 待解疑问

1. 正库 `theorems/Theorems/Field.lean` 里 GF p 的域性证明依赖哪些 Mathlib 引理？
2. Weierstrass.add 的公式在 x₁ = x₂ 且 y₁ ≠ y₂（不在曲线上）时的行为？（正库假定 OnCurve）
3. KDF 非整字节截断的正确实现（比特串语义）怎么写最干净？
