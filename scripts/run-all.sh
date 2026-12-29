#!/usr/bin/env bash
# Chạy toàn bộ kiểm tra trên cây mã của nhóm (starter/): pytest, rồi bandit, ruff, DAST-lite, fuzz nếu đã có.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PY="${PYTHON:-python3}"
cd "$ROOT/starter" || exit 2
echo "== pytest =="; $PY -m pytest -q -p no:cacheprovider 2>&1 | tail -1; rc=${PIPESTATUS[0]}
TARGETS=""; [ -d app ] && TARGETS="app"; [ -f ssctl.py ] && TARGETS="$TARGETS ssctl.py"; [ -f safesubmit_v0.py ] && [ -z "$TARGETS" ] && TARGETS="safesubmit_v0.py"
echo "== bandit -ll -ii ($TARGETS) =="; $PY -m bandit -q -r $TARGETS -ll -ii >/dev/null 2>&1 && echo sạch || echo "CÓ PHÁT HIỆN (hoặc chưa cài bandit)"
echo "== ruff =="; $PY -m ruff check . 2>&1 | tail -1
if [ -f scripts/dast_lite.py ]; then echo "== DAST-lite =="; $PY scripts/dast_lite.py 2>&1 | tail -1; fi
if [ -f fuzz/fuzz_validators.py ]; then echo "== fuzz =="; $PY fuzz/fuzz_validators.py 20000 2>&1 | tail -1; fi
exit $rc
