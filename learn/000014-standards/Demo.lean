import Standards.Basic
open Standards

/-!
# Demo：主定义（参考实现）

对应原项目 `lean/Standards/Fips202.lean`：
按「小步骤」逐条写出算法，忠实、可读，但逐位递归较慢。
条款表与所有定理陈述都以这里的定义为准；这里的名字是公开 API。
-/
namespace Demo

/-- 步骤 1：处理单个比特，1 计 1，0 计 0。 -/
def bitVal (b : Bool) : Nat := if b then 1 else 0

/-- 步骤 2：逐位扫描比特串，数出其中 true 的个数，返回 Nat。
    `Bits → Nat` 是函数类型：输入 Bits，输出 Nat。
    `| [] => ...` 与 `| b :: X => ...` 是按列表结构分情况（模式匹配）：
      []     空表（List.nil），没有 1，返回 0；
      b :: X 非空表（List.cons），b 是表头（一个 Bool），X 是表尾（剩下的 Bits），
             `::` 读作 "cons"，结果为「表头转 0/1 + 递归统计表尾」。
    例：ones [true, false, true] = 1 + (0 + (1 + 0)) = 3。 -/
def ones : Bits → Nat
  | [] => 0
  | b :: X => bitVal b + ones X

end Demo
