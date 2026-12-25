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

PYBIN=$(command -v python3 || command -v python)
if [[ $level == ref || $level == quick ]]; then
    "$PYBIN" -I ref/sm2_ref.py && pass "python ref/selftest" || fail "python ref/selftest"
fi
if [[ $level == lean || $level == quick ]]; then
    LAKE=$(command -v lake || echo "$HOME/.local/bin/lake")
    [[ -x $LAKE ]] || LAKE=/tmp/lean-dl/toolchain/bin/lake
    "$LAKE" build && pass "lake build" || fail "lake build"
fi
echo "check $level: OK"
