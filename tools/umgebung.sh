# Python with numpy, scipy and numba; set your own path with PY=... in tools/lokal.sh (not tracked)
[ -f "$(dirname "${BASH_SOURCE[0]}")/lokal.sh" ] && . "$(dirname "${BASH_SOURCE[0]}")/lokal.sh"
export PY=${PY:-python3}
