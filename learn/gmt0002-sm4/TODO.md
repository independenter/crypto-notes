# gmt0002-sm4 学习 TODO

起点：2026-12-24，工作区建成（Gmt0002.lean 逐条转写 + Kernel 附录 A 内核验证 + clauses.tsv 含 3 处 departure）。

## 基础（本轮已完成，待勾选复核）

- [ ] `lake build` 通过，Kernel 五条定理内核验证成功
- [ ] `lake env lean Main.lean` 打印 A.1 密文 68 1E DF 34 … 与 rk[0..3] = F12186F9 41662B61 5A6AB19A 7BA92077
- [ ] 通读 clauses.tsv 的 3 处 departure，能复述每处的证据链（Python 参考实现 → 向量 → Lean 内核定理）

## 进阶练习（呼应 learn/000014-standards/TODO.md 的 H03–H05、H17–H19）

- [ ] **换成带证明的取表**：把 `Array [i]!` 改为 `Vector` + `bound` tactic 范围证明（正库风格，练 H03–H04 学的 bound）
- [ ] **体验变异**：把 Gmt0002.lean 的 `% 256` 改回原文的 `mod 356`、或 S 盒换回 md 的错误值，看 Kernel 哪条定理失败——亲手做一次「变异测试抓错」
- [ ] **A.2 百万次迭代**：在 Main.lean 用 #eval 循环实现，人工比对密文 59 52 98 C7 C6 FD 27 1F 04 02 F8 04 C3 3D 3F 66
- [ ] **SM4 ↔ AES 对照笔记**（learn/000014-standards/TODO.md H17–H19）：Fips197.lean 的 SPN 轮结构 vs SM4 的 Feistel 变体；Sp80038a 的 ECB/CBC vs sample-tools 的软 SM4 ECB/CBC
- [ ] **Fast 孪生练习**：仿 Demo.lean / Demo/Fast.lean 给 SM4 写一个查表 T 合一的孪生并用 @[csimp] 连接

## 待解疑问

1. GB/T 32907-2016 相对 GM/T 0002-2012 除了改正这三处，还有别的文本差异吗？
2. sample-tools 里两份相同的 SM4 表/常量（SM4_SBOX 与 KE_SBOX）是各自独立的实现，为什么没有抽公共头？
3. 000014 正库的 `bound` tactic 是怎么从 `i : Fin 4` 推出 `4*i.val+3 < 16` 的？（读 `lean/Standards/Basic.lean`）
