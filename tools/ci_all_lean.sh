#!/usr/bin/env bash
# Build and verify all three Lean 4 packages of The Addressability Programme:
#   1. lean-modules/         (11 modules, 179 theorems; fetches base kernel sentry-bio/addressability-limit@97e31280b726)
#   2. lean-closed-loop/     (5 modules, 196 theorems)
#   3. lean-reading-ceiling/ (9 modules, 238 theorems & lemmas)
# Total: 25 proved modules, 613 theorems & lemmas, zero sorry outside Challenges/,
# axioms restricted strictly to {propext, Classical.choice, Quot.sound}.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
if [ ! -d "$ROOT/lean-modules" ] && [ -d "$ROOT/../lean-modules" ]; then
  ROOT="$(cd "$ROOT/.." && pwd)"
fi

echo "=== [1/3] lean-modules (11 modules, 179 theorems) ==="
(cd "$ROOT/lean-modules" && lake exe cache get && ./ci.sh)

echo "=== [2/3] lean-closed-loop (5 modules, 196 theorems) ==="
(cd "$ROOT/lean-closed-loop" && lake exe cache get && ./ci.sh)

echo "=== [3/3] lean-reading-ceiling (9 modules, 238 theorems & lemmas) ==="
(cd "$ROOT/lean-reading-ceiling" && lake exe cache get && ./ci.sh)

echo
echo "=== ALL 3 PACKAGES (25 MODULES, 613 THEOREMS & LEMMAS) BUILT AND VERIFIED CLEAN ==="
