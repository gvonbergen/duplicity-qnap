#!/bin/bash
set -euo pipefail
root=/share/test/.qpkg/Duplicity
mkdir -p "$root"; cd "$root"; tar xzf /data.gz
printf '#!/bin/sh\necho /share/test/.qpkg/Duplicity\n' >/sbin/getcfg
chmod +x /sbin/getcfg
./Duplicity.sh start
./Duplicity.sh restart
duplicity --version | grep -F "duplicity $1 "
./Duplicity.sh stop
[[ ! -L /usr/bin/duplicity ]]
if ./bin/duplicity --version; then exit 1; fi
echo sentinel >/usr/bin/duplicity
./Duplicity.sh start; ./Duplicity.sh stop; grep sentinel /usr/bin/duplicity
rm /usr/bin/duplicity; ./Duplicity.sh start
export HOME=/tmp/check GNUPGHOME=/tmp/check/gpg
mkdir -pm 700 "$GNUPGHOME"; cd "$HOME"
export PASSPHRASE=disposable-ci-only
run(){
  mkdir -p "$1/src" "$1/repo"; cd "$1"; shift
  url=file://$PWD/repo
  echo first >src/a; cp src/a original; touch src/b
  duplicity full "$@" src "$url"
  stamp=$(date +%s); sleep 2; echo second >src/a; rm src/b; touch src/c
  duplicity incremental "$@" src "$url"
  ls repo/*vol*.gpg
  duplicity restore --archive-dir "$PWD/cache" --time "$stamp" "$url" before
  cmp original before/a; [[ -e before/b && ! -e before/c ]]
  duplicity restore --archive-dir "$PWD/cache" "$url" after
  cmp src/a after/a; [[ -e after/c && ! -e after/b ]]; cd ..
}
run symmetric
gpg --batch --pinentry-mode loopback --passphrase '' --quick-generate-key test@example.invalid rsa2048 encr 1d
run public --encrypt-key "$(gpg --with-colons --list-keys | awk -F: '/^pub:/{print $5}')"
