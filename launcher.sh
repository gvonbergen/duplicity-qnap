#!/bin/sh
set -eu
self=$(readlink -f "$0")
root=$(cd "$(dirname "$self")/.." && pwd)
[ ! -e "$root/.disabled" ] || { echo "Duplicity disabled" >&2; exit 1; }
unset PYTHONHOME
export PYTHONPATH="$root/site" PYTHONNOUSERSITE=1 PYTHONDONTWRITEBYTECODE=1 PYTHONUTF8=1
exec "$root/python/bin/python3.11" -P "$root/site/bin/duplicity" "$@"
