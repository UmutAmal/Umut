#!/usr/bin/env bash
# Night Hunt — tüm testler. Her test kendi hata sayısıyla çıkar.
set -u
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Users/macbook/.local/bin/godot}"
TESTS="ragdoll_test balance_test damage_test weapon_test wave_test explosion_test"
FAIL=0
for t in $TESTS; do
  printf '\n\033[1m=== %s ===\033[0m\n' "$t"
  sb=$(mktemp -d)
  HOME="$sb" NH_WAVE="${NH_WAVE:-1}" perl -e 'alarm 300; exec @ARGV' -- \
    "$GODOT" --headless --path . -s "res://tests/$t.gd" 2>&1 \
    | grep -vE '^$|Godot Engine|resources still in use|ObjectDB instances|^ *at: '
  rc=${PIPESTATUS[0]}
  rm -rf "$sb"
  if [ "$rc" -ne 0 ]; then
    printf '\033[31mBAŞARISIZ (%s): %d hata\033[0m\n' "$t" "$rc"
    FAIL=$((FAIL + 1))
  fi
done
printf '\n=========================\n'
if [ "$FAIL" -eq 0 ]; then
  printf '\033[32mTÜM TESTLER GEÇTİ (%d test)\033[0m\n' "$(echo $TESTS | wc -w | tr -d ' ')"
else
  printf '\033[31m%d TEST BAŞARISIZ\033[0m\n' "$FAIL"
fi
exit "$FAIL"
