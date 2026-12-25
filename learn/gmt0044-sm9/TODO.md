# gmt0044-sm9 学习 TODO

起点：2026-12-25，MVP 工作区建成（第5部分参数 + 0044.1 §3.2 域塔 Fq2/Fq4/Fq12
+ §4.3 两个曲线群的点运算 + 0044.2 §5.4.2 H1/H2 + 0044.2 §5.3 / 0044.4 §5.3
两条主密钥链 + 验签 B5–B6 无配对部分）。

## 基础（2026-12-25 已验证通过）

- [x] `lake build` 干净通过（**18 jobs**），Kernel 18 条定理全部证明、无 `sorry`
- [x] 通读 ref/NOTES.md 与 anchors.json：分量序（高维在前）、塔 Fq[w]/(w¹²+2)、
      扭曲线 5u、H1/H2 前缀与 hlen=320 比特等约定的锁定依据
- [x] Python 参考实现复核：`python -I sm9_ref.py` = 31/33 PASS
      （两条 FAIL 均为标准文档数据缺陷：配对值未复现 S12、KatVectors 加密 privKey S21b）

## 锚点定理清单（Gmt0044/Kernel/）

| 定理 | 方式 | 内容 |
|---|---|---|
| q_of_t / n_of_t / tr_and_n / n_divides_phi12 | decide+kernel | q(t)、N(t)、tr=6t²+1、N\|Φ₁₂(q) |
| p1_on_curve / p2_on_curve | decide+kernel | P1∈E(Fq)、P2∈E'(Fq2)（分量序证据） |
| w12_eq_neg2 | **native_decide** | w·w¹¹=−2（f12Pow 良基递归内核归约不动，见 Curve.lean 注） |
| h1Sig / h1Enc | decide+kernel | H1(SM3 双块左截 320 比特) 双锚点 |
| t1Sig/t2Sig/t1Enc/t2Enc | decide+kernel | t1=H1+ks(ke)；t2·t1≡ks(ke)（回验乘法替代内核模幂） |
| dsA / ppubS / p / qb / deB | **native_decide** | 五条 256 位点乘锚点，每条独占一个 Lean 进程 |

## 本轮踩坑（详见 2026-12-25.md）

| 问题 | 修法 |
|---|---|
| 平方-乘循环奇偶位写成 e'（=e−1）的奇偶、折半用 e'/2 | 全部改为看 e'%2=0（e 奇）、折半 (e'+1)/2；四处（modPowAux/f2Pow/f12Pow/g1MulAux/g2MulAux） |
| Fq2 常数 3 写成 (3,0)（分量序是高维在前） | 改 (0,3)；g1Dbl 用 Nat 无此坑，g2Dbl 中招 |
| w¹²=−2 折回把 (−2)^k 预折成正剩余后再 subMod（双重取负），pow2Mod 又 range(e+1) 多乘一个 2 | 改 2^k mod Q + 按奇偶加/减；range e |
| `prefix` 是 Lean 关键字、P2 在 Fq2 abbrev 之前引用、Kernel 文件缺 `open Standards`（Bytes） | 改名 pfx；abbrev 前移；补 open |
| 0044.1 附录 B 配对值未复现 | 工作区不转写配对（诚实声明见 Gmt0044.lean / Kernel.lean 文件头） |

## 进阶练习

- [ ] **配对复现**（最大悬念）：按 GmSSL sm9_z256.c 逐行（含 projective Z-因子）比对，
      或抓取其它过标准示例的实现；复现后转写 0044.1 附录 B
- [ ] 加密链 KDF/MAC/SM4（0044.3 §5.4.3 / 0044.4 §5.4.5）落 Lean（附录 D K/C3 锚点已就绪）
- [ ] Fq12 序列化序 [11,5,8,2,10,4,7,1,9,3,6,0] 的转写与锚点（印刷 t/w/u 的 μ_N 成员性）
- [ ] 验签 B1/B2（h 范围、[N]S=O）Bool 逻辑补全；H2 的独立 KAT（配对复现后）
- [ ] 慢/快对照：f12 运算的 @[csimp] 练习（正确第一的原则下暂未做）

## 待解疑问

1. **配对归一化未复现**：第5部分示例 g/w/t/u 与本实现（带分母完整 Miller + R-ate
   结构）的配对有效指数到底差在哪？（ref/NOTES.md §三.1 有全部穷举记录）
2. 0044.2 §5.4.2 的 hlen 公式 md 两处排版不一（⌈hlen/v⌉ vs hlen/v），ceil 语义是
   从锚点反推的——标准原文（PDF）的准确公式怎么印的？
3. `native_decide` 在跨机器（尤其 arm64 macOS）上的可复现性：锚点定理依赖原生求值，
   换架构后 proof term（ofReduceBool）是否仍可检？（gmt0003-sm2 同样问题）
