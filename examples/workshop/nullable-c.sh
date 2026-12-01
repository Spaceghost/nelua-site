#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
stage=$(mktemp -d "${TMPDIR:-/tmp}/nelua-nullable-c.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
cd "$stage"

assets="$root/public/nelua/examples"
cp "$assets/nullable-c.nelua" "$assets/nullable-c-host.c" .
nelua=${NELUA:-nelua}
cc=${CC:-cc}
"$nelua" --cc "$cc" --cache-dir cache --print-c-header nullable-c.nelua > nullable-c.h
"$nelua" --cc "$cc" --cache-dir cache -c -o nullable-c.c nullable-c.nelua
"$cc" -std=c11 -c nullable-c.c -o nullable-c.o
"$cc" -std=c11 -Wall -Wextra -Werror nullable-c-host.c nullable-c.o -o nullable-c
./nullable-c

sed -n '
  /^struct nelua_optional_cstring_ {$/,/^};$/p
  /^nelua_optional_cstring_ nelua_optional_cstring____convert_1(.*) {$/,/^}$/p
  /^bool nelua_optional_cstring__has(.*) {$/,/^}$/p
  /^nelua_optional_cstring_ nullable_c_find_separator(.*) {$/,/^}$/p
  /^bool has_separator(.*) {$/,/^}$/p
' nullable-c.c > excerpt.c

for symbol in '^struct nelua_optional_cstring_' '^nelua_optional_cstring_ nelua_optional_cstring____convert_1' '^bool nelua_optional_cstring__has' '^nelua_optional_cstring_ nullable_c_find_separator' '^bool has_separator'; do
  grep -q "$symbol" excerpt.c
done
cp excerpt.c "$root/src/content/showcase/nullable-c.c"
cp nullable-c.h "$assets/nullable-c.h"
