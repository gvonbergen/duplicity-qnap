#!/bin/sh
set -eu
root=$(/sbin/getcfg Duplicity Install_Path -f /etc/config/qpkg.conf)
case "$root" in /share/*/.qpkg/Duplicity) ;; *) exit 1 ;; esac
link=/usr/bin/duplicity
target=$root/bin/duplicity
case "${1:-}" in
 start|restart)
  [ -x "$target" ] || exit 1
  rm -f "$root/.disabled"
  if [ -e "$link" ] || [ -L "$link" ]; then
   if [ "$(readlink "$link" || :)" != "$target" ]; then
    echo "Keeping existing $link; use $target instead" >&2
   fi
  else
   ln -s "$target" "$link"
  fi ;;
 stop)
  if [ "$(readlink "$link" 2>/dev/null || :)" = "$target" ]; then rm -f "$link"; fi
  touch "$root/.disabled" ;;
 *) exit 1 ;;
esac
