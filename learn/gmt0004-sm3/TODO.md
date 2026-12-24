# gmt0004-sm3 学习 TODO

起点：2026-12-24，按 `learn/HANDOVER-2026-12-24.md` 重写四件套并验证。

## 基础（已验证通过）

- [x] `lake build` 通过（13 jobs；`LEAN_NUM_THREADS=1`，`ELAN_HOME=/data/repo/lean/elan`）
- [x] `Gmt0004/Kernel.lean` 三条 `decide +kernel` 定理命中：A.1 "abc"、附录2 自检向量、A.2 "abcd"×16 双块
- [x] `lake env lean Main.lean` 打印三条杂凑值，与 Python 参考实现和公开值逐位一致
- [x] 修 `pad` 的 Nat 截断 bug（改 `Standards.mod` 整数取模），`Lemmas.pad_length` 内核证明 `64 ∣ (pad m).length`
- [x] 修 `CF` 缺 `V ⊕ ABCDEFGH` 末轮异或反馈且返回裸元组的问题，改为 `State := Vector Word 8`
- [x] `Gmt0004/Lemmas.lean`：`getElem_schedule` 递推、`rotl_xor`/`P0_xor`/`P1_xor` 代数性质
- [x] `Gmt0004/Fast.lean`：UInt32 孪生（schedule / rounds / CF / compress），`@[csimp] theorem CF_eq / compress_eq`

## 进阶练习（呼应 000014 Fips180）

- [ ] 逐轮锚点：把附录 A.1.4 的 64 轮 A–H 中间值写成 `Gmt0004/Kernel.lean` 的 `decide +kernel` 定理（当前只验终值）
- [ ] 变异测试：把 `pad` 改回 `((55 - m.length) % 64)`，看 `sm3_matches_A2` 如何失败
- [ ] SM3 ↔ SHA-256 对照笔记：消息扩展（P1 + 异或 vs σ0/σ1 + 加）、压缩反馈（⊕ vs +）、轮数（64 vs 64）

## 待解疑问

1. GB/T 32905-2016 相对 GM/T 0004-2012 除了文字勘误，算法本身有差异吗？
2. UInt32 的移位量按 mod 32 解释，与 BitVec 右移 ≥ 32 归零的语义不同；在 `Fast.rotl` 中如何以最小代价统一（当前用 `(32-k) % 32` 并单独处理 k=0）？
3. 000014 的 `recompile` 宏（`Basic/Recompile.lean`）如何把 `sm3` 的外层 `pad`/`ofWordsBE` 也一并换成字节直算版本？
