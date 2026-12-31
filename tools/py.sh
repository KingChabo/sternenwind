#!/bin/bash
# start a Python tool: tools/py.sh leib3.py leib_w
cd "$(dirname "$0")"; . ./umgebung.sh; exec $PY "$@"
