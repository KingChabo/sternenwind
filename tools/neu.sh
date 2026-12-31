#!/bin/bash
# rebuild Luna and Emi and photograph them from all sides: neu.sh [luna] [emi]
cd "$(dirname "$0")/.."; N=${@:-luna emi}
for n in $N; do tools/py.sh gaeste.py $n 2>&1 | tail -4 & done; (cd tools; python3 gaestetex.py; python3 gesicht.py $N) 2>&1 | tail -4 & wait
timeout 60 ${GODOT:-godot} --headless --path . --import 2>&1 | grep -iE "error|failed" | head -5
i=0; for n in $N; do T=50 SPUR=$i tools/gpu.sh res://studio.tscn -- gast $n 2>&1 | grep -iE "error|shots" | head -8 & i=$((i+1)); done; wait
