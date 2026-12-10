#!/bin/sh
total=0
for item in alpha beta gamma delta epsilon zeta eta theta iota kappa; do
  case "$item" in
    *a) total=$((total + ${#item}));;
    *) total=$((total + 1));;
  esac
done
index=0
while [ "$index" -lt 100 ]; do
  total=$((total + index % 7))
  index=$((index + 1))
done
printf '%s\n' "$total"
