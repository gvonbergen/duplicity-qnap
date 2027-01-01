#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
v=${1:-$(cat VERSION)}
[[ $v =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 2
rev=1
mkdir -p work dist
if [[ $v == "$(cat VERSION)" ]]; then
  rev=$(cat REVISION); cp duplicity.lock work/engine.lock
else
  python3 upstream.py "$v" > work/engine.lock
fi
tag=v$v-r$rev
[[ $rev =~ ^[0-9]+$ ]] && grep -Fq "duplicity==$v " work/engine.lock || exit 1
qdk=7b038f7ad81304cc3a05792c338b01ab4e2e27f7
if [[ ! -d QDK ]]; then
  git init -q QDK
  git -C QDK fetch --depth=1 https://github.com/qnap-dev/QDK.git "$qdk"
  git -C QDK checkout -q --detach FETCH_HEAD
fi
[[ $(git -C QDK rev-parse HEAD) == "$qdk" && -z $(git -C QDK status --porcelain) ]] || exit 1
rm -rf work/pkg work/test
cp -R pkg work/pkg
sed "s/^QPKG_VER=.*/QPKG_VER=\"$v\"/" pkg/qpkg.cfg > work/pkg/qpkg.cfg
cp QDK/shared/template/package_routines work/pkg/
p=work/pkg/x86_64
mkdir -p "$p/bin"
cp launcher.sh "$p/bin/duplicity"
if [[ ! -f work/python.tgz ]]; then
  curl -fLsS --retry 3 'https://github.com/astral-sh/python-build-standalone/releases/download/20261124/cpython-3.11.18%2B20261124-x86_64-unknown-linux-gnu-install_only_stripped.tar.gz' -o work/python.tgz
fi
echo 'd873f435e58d396a18858d4f52a335f1abe8cea385cb9d411ec511f958249d54  work/python.tgz' | shasum -a 256 -c -
tar xzf work/python.tgz -C "$p"
stdlib="$p/python/lib/python3.11"
rm -rf "$stdlib/ensurepip" "$stdlib/site-packages"
rm -f "$stdlib"/lib-dynload/_dbm.*.so "$p"/python/bin/pip*
# The standalone interpreter embeds Python. No supported extension needs libpython.
lib="$p/python/lib"
rm -rf "$lib"/libpython*.so* "$lib"/libtcl* "$lib"/tcl* "$lib"/tk* "$lib"/itcl* "$lib"/thread* \
  "$p/python/include" "$lib/pkgconfig" "$p"/python/bin/{idle*,*-config,2to3*} \
  "$stdlib"/{idlelib,tkinter,turtledemo,turtle.py,lib2to3,lib-dynload/_tkinter*.so}
cp -R notices "$p/"
cp NOTICES.md LICENSE "$p/"
uv pip install --target "$p/site" --python-platform x86_64-manylinux_2_17 --python-version 3.11 --only-binary :all: --no-deps --require-hashes -r deps.lock -r work/engine.lock
# Avoid embedding host paths in generated entry points.
for f in "$p"/site/bin/*; do sed '1s|^#!.*python.*|#!/usr/bin/env python3|' "$f" > work/script; cat work/script > "$f"; done
python3 sources.py "$v"
docker build -q -t duplicity-qdk .
docker run --rm --network none -v "$PWD/work/pkg:/work" -w /work duplicity-qdk --build-arch x86_64 --gzip
pkg=Duplicity_${v}_x86_64.qpkg
python3 extract.py "work/pkg/build/$pkg" > work/data.gz
docker build -q --platform linux/amd64 -t duplicity-test - < Test.Dockerfile
docker run --rm --platform linux/amd64 --network none -v "$PWD/work/data.gz:/data.gz:ro" -v "$PWD/test.sh:/test.sh:ro" duplicity-test bash /test.sh "$v"
mkdir -p "dist/$tag"
cp work/sources.tar.gz "work/pkg/build/$pkg" "dist/$tag/"
cat deps.lock work/engine.lock > "dist/$tag/wheels.lock"
(cd "dist/$tag" && shasum -a 256 "$pkg" wheels.lock sources.tar.gz > SHA256SUMS)
