-- 学习实验：用 notes/000014-standards/lean 中的 FIPS 202 定义跑通 SHA3-256("abc")。
-- 依赖由同目录 lakefile.toml 的 [[require]] 以相对路径 ../../notes/000014-standards/lean 引入；
-- 运行：lake env lean Main.lean（或 lake build）。

-- import 加载模块及其传递依赖，让声明可用，但名字仍带完整命名空间路径；
-- open 只打开命名空间，允许省略前缀，不加载任何代码。
-- 例如这里可以不写 open，改用全名 Standards.bytesOfBitsLsb、Standards.Fips202.SHA3_256。
import Standards.Fips202.Fast
import Demo.Fast
open Standards Fips202

-- 本行导入的 Standards.Fips202.Fast 位于 lean/Standards/Fips202/Fast.lean：
-- 它用 UInt64 lane 定义加速孪生，并以 @[csimp] 定理（KECCAK_p_eq / SPONGE_eq / KECCAK_eq）
-- 证明孪生等于原定义，编译代码因此自动调用孪生；#eval 算的仍是 FIPS 202 定义的值。
-- 依赖链：lean/Standards/Fips202/Fast.lean → Lemmas.lean + ../Fips202.lean → ../Basic.lean（比特/字节转换）。
-- 对照条款表：lean/Standards/Fips202/clauses.tsv 的 6.1 行。

-- 字节 → 比特 → 哈希 → 字节：
--   [0x61, 0x62, 0x63] 是 "abc" 的字节；
--   bitsOfBytesLsb（lean/Standards/Basic.lean:93）按低位在前展开为 24 位比特串；
--   SHA3_256（lean/Standards/Fips202.lean:232，FIPS 202 6.1）即 KECCAK 512 (M ++ [0, 1]) 256：
--     c = 512、r = 1088、pad10s1 填充、24 轮 KECCAK-p[1600,24]，挤出 256 比特；
--   bytesOfBitsLsb (n := 32)（lean/Standards/Basic.lean:101）按低位在前重组为 32 字节。
-- FIPS 202 原文作用在比特串上，所以必须显式写明字节与比特的编号顺序（Lsb = 低位优先）。
#eval bytesOfBitsLsb (n := 32) (SHA3_256 (bitsOfBytesLsb [0x61, 0x62, 0x63]))  -- 3a 98 5d a7 …

/-- 关于 SHA3-256 的一个实现，证明需要做什么。
    Correct 不是算法，而是一个 Prop（规格）：
    对任意把字节列表 Bytes 映到 32 字节定长数组 Vector Byte 32 的 f，
    若对所有输入 M 都有 f M 等于本库按 FIPS 202 定义的 SHA3-256，则 f 正确。
    要完成验证需写 theorem my_impl_correct : Correct my_impl := by ...
    右侧的 SHA3_256 取自 lean/Standards/Fips202.lean，与 #eval 实际调用的 Fast 孪生由 @[csimp] 定理保证相等。 -/
def Correct (f : Bytes → Vector Byte 32) : Prop :=
  ∀ M, f M = bytesOfBitsLsb (SHA3_256 (bitsOfBytesLsb M))

-- ============================================================
-- 两文件演示：照原项目把「主定义」与「加速孪生」分开
--   Demo.lean      ≈ lean/Standards/Fips202.lean      （主定义 Demo.ones）
--   Demo/Fast.lean ≈ lean/Standards/Fips202/Fast.lean （孪生 Demo.Fast.ones + @[csimp] 定理）
-- 上面只需 import Demo.Fast，它会自动 import Demo。
-- ============================================================

-- 表面调用 Demo.ones，编译后自动走 Demo.Fast.ones，输出 3
#eval Demo.ones [true, false, true, true]
-- #reduce 由内核直接归约原定义（不经过 csimp），同样得到 3
#reduce Demo.ones [true, false, true, true]
-- 查看这条连接两个实现的等式定理
#check Demo.Fast.ones_eq
