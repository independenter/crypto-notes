import Demo
open Standards

/-!
# Demo.Fast：加速孪生

对应原项目 `lean/Standards/Fips202/Fast.lean`：
- 子命名空间 `Demo.Fast` ≈ `Standards.Fips202.Fast`
- `def ones` ≈ `Fast.KECCAK`（用更高效的实现）
- `@[csimp] theorem ones_eq` ≈ `@[csimp] KECCAK_eq`（证明孪生等于主定义）

主定义不变，编译后的代码看到 `Demo.ones` 就自动改调 `Demo.Fast.ones`。
-/
namespace Demo.Fast

/-- 快实现：用 List.countP 一次扫完，对应 Fast.lean 里的 Lanes / round / sponge。 -/
def ones (X : Bits) : Nat := X.countP id

/-- 关键：证明两个实现相等，并打上 @[csimp]。
    `@[csimp]` 只能附在等式定理上，因此替换是带证明的，不改变语义。 -/
@[csimp] theorem ones_eq : @Demo.ones = @ones := by
  funext X
  -- 对列表 X 做归纳：先证空表，再证「若对表尾成立，则对整表成立」
  induction X with
  | nil => rfl
  -- cons b X ih 不是我们定义的变量，而是 induction 自动引入的「非空表」分支：
  --   b  = 表头（Bool），X = 表尾（Bits），
  --   ih = 归纳假设（induction hypothesis）：对表尾已有 Demo.ones X = ones X。
  -- cases b 按表头真假分两种情况；<;> 让 simp 对两种情况都执行；
  -- simp 展开两边的定义、用 ih 替换表尾，Nat.add_comm 处理 1 + a 与 a + 1 的顺序差异。
  | cons b X ih => cases b <;> simp [Demo.ones, Demo.bitVal, ones, ih, Nat.add_comm]

end Demo.Fast
