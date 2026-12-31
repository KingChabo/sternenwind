#!/bin/bash
# only rebuild the meshes (cloth and faces stay): 6 at a time
cd "$(dirname "$0")"; . ./umgebung.sh; printf '%s\n' kaya riku yuna shin mira taro selene arion mei bram | nice xargs -P 6 -I{} sh -c '$PY figur.py {} 2>&1 | grep -iE "error|punkte"'
