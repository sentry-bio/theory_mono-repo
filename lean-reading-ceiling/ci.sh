#!/usr/bin/env bash
# Lean 4 CI for Reading Ceiling, Epistatic Memory, and Four-Point Certificate (9 modules).
# Mirrors `lean-modules/ci.sh` and `lean-closed-loop/ci.sh` on pinned Lean 4.34.0-rc1 & Mathlib.
set -euo pipefail
cd "$(dirname "$0")"

TOOLCHAIN_BIN="$HOME/.elan/toolchains/leanprover--lean4---v4.34.0-rc1/bin"
if [ -d "$TOOLCHAIN_BIN" ]; then
  export PATH="$TOOLCHAIN_BIN:$PATH"
fi

PERMITTED="propext, Classical.choice, Quot.sound"
MODULES=(ReadingCeiling RoomReadingBranching NoisyReader CladeWeld EqualInput QLetter Memory MemoryDepth Certificate)
fail() { echo "FAIL: $*" >&2; exit 1; }
step() { echo; echo "######## $*"; }

step "0. toolchain"
cat lean-toolchain; lean --version; lake --version

step "1. lake build (ReadingCeilingModules)"
t0=$(date +%s)
lake build
t1=$(date +%s)
echo "lake build: $((t1 - t0)) s"

step "2. axiom check (permitted: $PERMITTED)"
roots=$(python3 -I - <<'PY'
import tomllib
cfg = tomllib.load(open("lakefile.toml", "rb"))
lib = [l for l in cfg["lean_lib"] if l["name"] == "ReadingCeilingModules"][0]
print("\n".join(sorted(lib["roots"])))
PY
)
listed=$(grep -oE '^  `[A-Za-z]+,?$' axcheck/AxiomCheck.lean | tr -d ' `,' | sort)
[ "$roots" = "$listed" ] || fail "AxiomCheck.lean module list differs from lakefile.toml roots"
t0=$(date +%s)
lake env lean axcheck/AxiomCheck.lean | tee axcheck/ReadingCeiling_axioms.log
t1=$(date +%s)
echo "axiom check: $((t1 - t0)) s"
grep -q "== AXIOM CHECK PASSED" axcheck/ReadingCeiling_axioms.log || fail "axiom check did not pass"

step "3. sorry check (outside Challenges/)"
python3 -I check_sorry.py

step "4. challenges: build and compare sorry count with the twin's theorem/lemma count"
t0=$(date +%s)
lake build Challenges
t1=$(date +%s)
echo "lake build Challenges: $((t1 - t0)) s"
bad=0
total_thm=0; total_sorry=0
for m in "${MODULES[@]}"; do
  thm=$(grep -cE '^(private +|protected +)?(theorem|lemma) ' "$m.lean")
  tok=$(python3 -I check_sorry.py --count "Challenges/$m.lean" | awk '{print $1}')
  decl=$(lake env lean "Challenges/$m.lean" 2>&1 | grep -c "declaration uses" || true)
  printf "%-22s theorems(twin)=%-3s sorry-tokens=%-3s sorry-declarations=%-3s" "$m" "$thm" "$tok" "$decl"
  if [ "$thm" = "$tok" ] && [ "$thm" = "$decl" ]; then echo " ok"; else echo " MISMATCH"; bad=1; fi
  total_thm=$((total_thm + thm)); total_sorry=$((total_sorry + decl))
done
echo "total: $total_thm theorems/lemmas in lean-reading-ceiling/, $total_sorry sorry declarations in Challenges/"
[ "$bad" = 0 ] || fail "a challenge file's sorry count differs from its twin's theorem/lemma count"

step "ALL CHECKS PASSED"
