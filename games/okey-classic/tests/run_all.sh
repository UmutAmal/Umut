#!/usr/bin/env bash
# Okey — tüm testler tek komutta.
set -u
G="${GODOT:-/Users/macbook/.local/bin/godot}"
P="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
for t in meld_test game101_test save_test skin_test bot101_test arrange_test; do
  sb=$(mktemp -d)
  out=$(HOME=$sb perl -e 'alarm 400; exec @ARGV' -- "$G" --headless --path "$P" -s "res://tests/$t.gd" 2>&1)
  rc=$?
  rm -rf "$sb"
  line=$(echo "$out" | grep -E "^\[okey|açılan |komşuluk " | tail -1)
  [ $rc -ne 0 ] && fail=$((fail+1))
  printf "  %-16s %s\n" "$t" "${line:-ÇALIŞMADI}"
  echo "$out" | grep "✗" | head -3
done
echo
if [ $fail -eq 0 ]; then echo "[okey] TÜM TESTLER GEÇTİ"; else echo "[okey] $fail test grubu BAŞARISIZ"; fi
exit $fail
