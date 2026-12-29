#!/usr/bin/env bash
# Thu thập bằng chứng pytest theo từng lab vào starter/evidence/labN/pytest_<nhãn>.txt
# Dùng: scripts/collect_evidence.sh before   (trước khi sửa lab)   |   scripts/collect_evidence.sh after   (sau khi sửa)
# Có thể giới hạn một lab: scripts/collect_evidence.sh after lab3
set -u
LABEL="${1:-before}"; ONLY="${2:-}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EV="$ROOT/starter/evidence"
PY="${PYTHON:-python3}"
declare -A SEL=(
  [lab1]="tests/test_lab1_2_baseline.py -k \"not lab2\""
  [lab2]="tests/test_lab1_2_baseline.py -k lab2"
  [lab3]="tests/test_lab3_input.py"
  [lab4]="tests/test_lab4_injection.py"
  [lab5]="tests/test_lab5_access.py"
  [lab6]="tests/test_lab6_files.py"
  [lab7]="tests/test_lab7_data.py"
  [lab8]="tests/test_lab8_quality.py"
)
for lab in lab1 lab2 lab3 lab4 lab5 lab6 lab7 lab8; do
  [ -n "$ONLY" ] && [ "$ONLY" != "$lab" ] && continue
  mkdir -p "$EV/$lab"
  ( cd "$ROOT/starter" && eval "$PY -m pytest ${SEL[$lab]} -q -o addopts= -p no:cacheprovider --tb=no" 2>&1 | tail -n 400 ) > "$EV/$lab/pytest_$LABEL.txt"
done
if [ -z "$ONLY" ] || [ "$ONLY" = lab8 ]; then
  TARGETS=""; [ -d "$ROOT/starter/app" ] && TARGETS="app"; [ -f "$ROOT/starter/ssctl.py" ] && TARGETS="$TARGETS ssctl.py"; [ -z "$TARGETS" ] && TARGETS="safesubmit_v0.py"
  ( cd "$ROOT/starter" && $PY -m bandit -q -r $TARGETS -f txt 2>&1 | grep -v WARNING ) > "$EV/lab8/bandit_$LABEL.txt"
  ( cd "$ROOT/starter" && $PY -m ruff check --select E,F,B,S --isolated --line-length 130 $TARGETS 2>&1 | tail -n 150 ) > "$EV/lab8/ruff_$LABEL.txt"
fi
echo "xong: $EV (nhãn: $LABEL)"
