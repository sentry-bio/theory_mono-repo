#!/usr/bin/env bash
# import_prereg00-16.sh — copy the dated registration folders (PREREG00–16) into the theory repo unchanged.
#
#   DRY_RUN=1 (default) lists what would be copied.   DRY_RUN=0 copies.   Never commits.
#
# What it copies: the fourteen dated folders under ~/Documents/addressability-*-2026-* into
#   experiments/prereg00-16/<folder>/   (scripts, run logs, results, registration copies, as they are)
# What it refuses, by the standing data obligations:
#   - addressability-atlas-inputs/            base-map copies (catalogue_coordinates.npz 195 MB, reference.tsv) — not a registration folder
#   - addressability-theory-2026-10-09-recovered/   a 3,023-file recovery of the worktree; holds closure/intmemoir/raw_intmemoir_data.zip,
#                                             gate-kegg/kegg_profiles_868.npz and reference_manifest.csv — intMEMOIR and KEGG material
#                                             that must not be redistributed (registrations/README.md, data-use notes)
#   - any *.npz over 20 MB, any *.zip, *.h5, raw sequence files
# hc-31 material (hc31.py, bridge_hc31*.json/log): derived analyses, copied; the authorship obligation on anything built on
#   PREREG14 (P. Dylan Rich, Albert K. Lee) is recorded in the README this script writes.
set -euo pipefail
DRY=${DRY_RUN:-1}
REPO=${REPO:-$HOME/theory_mono-repo}
SRC=${SRC:-$HOME/Documents}
DEST=$REPO/experiments/prereg00-16
EXCL_DIRS=(addressability-atlas-inputs addressability-theory-2026-10-09-recovered)
R="rsync -a --stats --max-size=20m --exclude='*.zip' --exclude='*.h5' --exclude='*.fna*' --exclude='*.faa*' --exclude='*.fastq*' --exclude='__pycache__/' --exclude='.DS_Store'"
[ "$DRY" = 1 ] && R="$R --dry-run"
total=0
for d in "$SRC"/addressability-*; do
  b=$(basename "$d"); skip=0
  for e in "${EXCL_DIRS[@]}"; do [ "$b" = "$e" ] && skip=1; done
  if [ $skip = 1 ]; then printf "%-52s SKIPPED (data obligation)\n" "$b"; continue; fi
  [ "$DRY" = 1 ] || mkdir -p "$DEST/$b"
  n=$(eval $R "'$d/'" "'$DEST/$b/'" | awk '/Number of (regular )?files transferred/{gsub(",","",$NF); print $NF}')
  printf "%-52s %4s files\n" "$b" "$n"; total=$((total+n))
done
echo "total $total files -> $DEST   (DRY_RUN=$DRY)"
if [ "$DRY" != 1 ]; then
cat > "$DEST/README.md" <<'EOF'
# experiments/prereg00-16 — the first seventeen registrations, as they ran

Copied unchanged from the dated folders on Rohit's Mac (`~/Documents/addressability-*-2026-09-25 … 10-08`) on the date of the
commit that added this directory. Each folder is the folder of record named in `registrations/README.md` for ledger rows 00 to 16;
its scripts, run logs and results are the evidence behind those verdicts. Nothing here is edited; index it, hash it, cite it.

Not copied, by the data-use obligations recorded in the ledger: the base-map input copies (`addressability-atlas-inputs`), and the
recovered worktree of 9 October, which holds intMEMOIR raw data and the KEGG profiles (analysed in place, never redistributed).

Anything built on PREREG14 (`addressability-direction-2026-09-30/bridge_hc31*`, `addressability-hippocampus-2026-09-25`) uses the
hc-31 dataset: publications must list P. Dylan Rich and Albert K. Lee as authors.
EOF
echo "README written; review, then: git add experiments/prereg00-16 && git commit"
fi
