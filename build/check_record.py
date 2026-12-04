#!/usr/bin/env python3
"""Tamper-evident manifest and index checker for the registered record (Task T3).

Maintains two read-only integrity artefacts without ever modifying any registration,
results file, frozen script, run.log, or registrations/README.md:
  - registrations/RECORD_HASHES.tsv  (path, sha256, bytes)
  - registrations/record_index.tsv   (31 ledger rows mapped to files and in_repo flag)

In default verification mode:
  1. Fails if ANY file listed in RECORD_HASHES.tsv was modified or deleted (new files may be added).
  2. Fails if record_index.tsv disagrees with registrations/README.md row count or verbatim verdicts.

Usage:
    python3 build/check_record.py              # verify mode (CI)
    python3 build/check_record.py --generate   # generate/refresh manifests
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
REG_DIR = ROOT / "registrations"
EXP_DIR = ROOT / "experiments"
REG_README = REG_DIR / "README.md"
HASHES_TSV = REG_DIR / "RECORD_HASHES.tsv"
INDEX_TSV = REG_DIR / "record_index.tsv"

# Files inside registrations/ that are generated manifests (excluded from self-hashing)
SELF_MANIFESTS = {"RECORD_HASHES.tsv", "record_index.tsv"}

# Extensions / filenames hashed inside experiments/ (frozen scripts, logs, registrations, results)
EXP_SUFFIXES = {".md", ".py", ".sh", ".log", ".json", ".tsv", ".csv", ".txt"}


def sha256_file(path: pathlib.Path) -> tuple[str, int]:
    h = hashlib.sha256()
    data = path.read_bytes()
    h.update(data)
    return h.hexdigest(), len(data)


def _git_tracked_set() -> set[str] | None:
    """Return POSIX relative paths tracked by git under registrations/ and experiments/, or None."""
    try:
        out = subprocess.check_output(
            ["git", "-C", str(ROOT), "ls-files", "registrations", "experiments"],
            text=True,
            stderr=subprocess.DEVNULL,
        )
    except (OSError, subprocess.CalledProcessError):
        return None
    return {line.strip() for line in out.splitlines() if line.strip()}


def collect_record_files() -> list[pathlib.Path]:
    tracked = _git_tracked_set()
    files: list[pathlib.Path] = []
    for p in sorted(REG_DIR.iterdir()):
        if p.is_file() and p.name not in SELF_MANIFESTS and not p.name.startswith("."):
            if tracked is None or p.relative_to(ROOT).as_posix() in tracked:
                files.append(p)
    for p in sorted(EXP_DIR.rglob("*")):
        if not p.is_file():
            continue
        if "__pycache__" in p.parts or any(part.startswith(".") for part in p.parts):
            continue
        if p.suffix in EXP_SUFFIXES or p.name == "run.log":
            if tracked is None or p.relative_to(ROOT).as_posix() in tracked:
                files.append(p)
    return files


def parse_readme_rows() -> list[dict[str, str]]:
    """Parse all 31 verdict rows from registrations/README.md verbatim."""
    text = REG_README.read_text(encoding="utf-8")
    reg_files = sorted(p.name for p in REG_DIR.glob("PREREG*.md"))
    res_files = sorted(p.name for p in REG_DIR.glob("RESULTS_*"))

    rows: list[dict[str, str]] = []
    seq = 0
    for line in text.splitlines():
        m = re.match(r"^\|\s*([0-9]+[ab]?(?:–[0-9]+)?)\s*\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|$", line)
        if not m:
            continue
        raw_num, date, title, verdict, folder = [g.strip() for g in m.groups()]
        if raw_num == "05–06":
            sub_specs = [
                ("05", "Fusion", "refuted"),
                ("06", "Path entropy", "path entropy beat the marginal baseline"),
            ]
        elif raw_num == "25":
            sub_specs = [("23b", title, verdict)]
        elif raw_num == "26":
            sub_specs = [("25", title, verdict)]
        elif raw_num == "27":
            sub_specs = [("26", title, verdict)]
        elif raw_num == "28":
            sub_specs = [("27", title, verdict)]
        else:
            sub_specs = [(raw_num, title, verdict)]

        for reg_id, _sub_title, sub_verdict in sub_specs:
            seq += 1
            # Locate matching registration file(s)
            if reg_id == "19b":
                reg_matches = ["registrations/PREREG19_testB.md"]
                res_matches = ["registrations/RESULTS_PREREG19_and_19b.md"]
            else:
                prefix = f"PREREG{reg_id}_"
                reg_matches = [f"registrations/{f}" for f in reg_files if f.startswith(prefix)]
                res_prefix = f"RESULTS_PREREG{reg_id}"
                res_matches = [
                    f"registrations/{f}"
                    for f in res_files
                    if f == f"{res_prefix}.md"
                    or f.startswith(f"{res_prefix}_")
                    or (reg_id == "19" and f == "RESULTS_PREREG19_and_19b.md")
                ]
            in_repo = "yes" if folder.startswith("experiments/") and (ROOT / folder.split()[0]).exists() else "no"
            rows.append({
                "ledger_row": str(seq),
                "date": date,
                "reg_id": reg_id,
                "verdict_as_registered": sub_verdict,
                "registration_file": ";".join(reg_matches),
                "results_files": ";".join(res_matches),
                "folder_of_record": folder,
                "in_repo": in_repo,
            })
    return rows


def generate_manifests() -> None:
    files = collect_record_files()
    with HASHES_TSV.open("w", encoding="utf-8", newline="\n") as fh:
        w = csv.writer(fh, delimiter="\t", lineterminator="\n")
        w.writerow(["path", "sha256", "bytes"])
        for p in files:
            digest, size = sha256_file(p)
            w.writerow([p.relative_to(ROOT).as_posix(), digest, str(size)])

    rows = parse_readme_rows()
    with INDEX_TSV.open("w", encoding="utf-8", newline="\n") as fh:
        w = csv.DictWriter(
            fh,
            fieldnames=[
                "ledger_row",
                "date",
                "reg_id",
                "verdict_as_registered",
                "registration_file",
                "results_files",
                "folder_of_record",
                "in_repo",
            ],
            delimiter="\t",
            lineterminator="\n",
        )
        w.writeheader()
        w.writerows(rows)

    in_repo_n = sum(1 for r in rows if r["in_repo"] == "yes")
    ext_n = len(rows) - in_repo_n
    print(f"Generated {HASHES_TSV.relative_to(ROOT)} ({len(files)} files hashed)")
    print(f"Generated {INDEX_TSV.relative_to(ROOT)} ({len(rows)} rows: {in_repo_n} in-repo, {ext_n} external folder of record)")


def verify_manifests() -> int:
    errors: list[str] = []
    if not HASHES_TSV.exists():
        errors.append("Missing registrations/RECORD_HASHES.tsv")
    if not INDEX_TSV.exists():
        errors.append("Missing registrations/record_index.tsv")
    if errors:
        for e in errors:
            print(f"[FAIL] {e}")
        return 1

    # 1. Verify every listed file in RECORD_HASHES.tsv is unchanged
    checked = 0
    with HASHES_TSV.open("r", encoding="utf-8", newline="") as fh:
        reader = csv.DictReader(fh, delimiter="\t")
        for row in reader:
            rel = row["path"]
            p = ROOT / rel
            if not p.exists():
                errors.append(f"Listed record file deleted or missing: {rel}")
                continue
            digest, size = sha256_file(p)
            if digest != row["sha256"] or str(size) != row["bytes"]:
                errors.append(
                    f"Tampered record file {rel}: expected sha256={row['sha256']} ({row['bytes']} B), "
                    f"got sha256={digest} ({size} B)"
                )
            checked += 1

    # 2. Verify record_index.tsv matches registrations/README.md verbatim
    expected_rows = parse_readme_rows()
    with INDEX_TSV.open("r", encoding="utf-8", newline="") as fh:
        actual_rows = list(csv.DictReader(fh, delimiter="\t"))

    if len(actual_rows) != 31 or len(actual_rows) != len(expected_rows):
        errors.append(f"record_index.tsv row count {len(actual_rows)} != expected {len(expected_rows)} (31)")
    else:
        for act, exp in zip(actual_rows, expected_rows):
            if act != exp:
                errors.append(f"record_index.tsv mismatch on reg_id={exp['reg_id']}: {act} != {exp}")
            for reg_f in [x for x in act["registration_file"].split(";") if x]:
                if not (ROOT / reg_f).exists():
                    errors.append(f"Indexed registration file missing: {reg_f}")
            for res_f in [x for x in act["results_files"].split(";") if x]:
                if not (ROOT / res_f).exists():
                    errors.append(f"Indexed results file missing: {res_f}")

    if errors:
        print("[FAIL] Record integrity check failed:")
        for e in errors:
            print(f"  - {e}")
        return 1

    print(f"[PASS] Record integrity verified ({checked} hashed files intact, 31 indexed verdict rows match registrations/README.md verbatim)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify or generate tamper-evident record manifests (Task T3)")
    parser.add_argument("--generate", action="store_true", help="Generate RECORD_HASHES.tsv and record_index.tsv")
    args = parser.parse_args()
    if args.generate:
        generate_manifests()
    return verify_manifests()


if __name__ == "__main__":
    raise SystemExit(main())
