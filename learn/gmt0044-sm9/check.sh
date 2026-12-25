#!/usr/bin/env bash
# 学习区检查脚本（仿 notes/000014-standards/check.sh 的 quick 口径，轻量版）：
#   ./check.sh          = Python 参考实现自检 + lake build
#   ./check.sh ref      只跑 Python 自检
#   ./check.sh lean     只跑 lake build
# 前置：WSL（Lean 4.34.1 已装在 ~/.local/bin）；ref/ 下 python -I 可运行。
cd "$(dirname "$0")" || exit 1
level=${1:-quick}
fail() { echo "[FAIL] $*"; exit 1; }
pass() { echo "[PASS] $*"; }

if [[ $level == ref || $level == quick ]]; then
    python -I ref/sm9_ref.py && pass "python ref/selftest" || fail "python ref/selftest"
fi
if [[ $level == lean || $level == quick ]]; then
    lake build && pass "lake build" || fail "lake build"
fi
echo "check $level: OK"
