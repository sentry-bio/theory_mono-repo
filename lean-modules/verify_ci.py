#!/usr/bin/env python3
"""Lean 4 verification & CI gate for lean-modules/ (Task T1).

Enforces four invariants across all 11 downstream ActiveGeometry modules:
  1. Zero `sorry` or `admit` anywhere outside `Challenges/`.
  2. Exact theorem-to-`sorry` parity between every `ActiveGeometry/<M>.lean` and `Challenges/<M>.lean`
     (ignoring comments).
  3. Every `#print axioms` log in `axcheck/*_axioms.log` and live Lean axiom check uses strictly
     `{propext, Classical.choice, Quot.sound}` and never `sorryAx`.
  4. Optional live `lake build` + `axcheck` + `Challenges` type-check when `--run-lake` is passed
     (either directly in `lean-modules/` or against a pre-built kernel tree via `--kernel-dir`).

Usage:
    python3 lean-modules/verify_ci.py [--run-lake] [--kernel-dir PATH]
"""
from __future__ import annotations

import argparse
import os
import pathlib
import re
import subprocess
import sys

LEAN_ROOT = pathlib.Path(__file__).resolve().parent
ACT_DIR = LEAN_ROOT / "ActiveGeometry"
CHAL_DIR = LEAN_ROOT / "Challenges"
AX_DIR = LEAN_ROOT / "axcheck"

ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}

EXPECTED_MODULES = [
    "AuditFactors",
    "BalloonCapacity",
    "BalloonPacking",
    "CausalSeparation",
    "ClockUniversality",
    "CoarseConverse",
    "Heredity",
    "Persistent",
    "RateTail",
    "Rigidity",
    "Window",
]


def strip_lean_comments(src: str) -> str:
    """Remove Lean block comments `/- ... -/` (handling nesting) and line comments `-- ...`."""
    out: list[str] = []
    i, n, depth = 0, len(src), 0
    while i < n:
        if depth == 0 and src[i:i + 2] == "--":
            while i < n and src[i] != "\n":
                i += 1
            continue
        if src[i:i + 2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and src[i:i + 2] == "-/":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            out.append(src[i])
        i += 1
    return "".join(out)


def check_static_invariants() -> tuple[list[str], dict[str, int]]:
    errors: list[str] = []
    counts: dict[str, int] = {}

    found_mods = sorted(p.stem for p in ACT_DIR.glob("*.lean"))
    if found_mods != EXPECTED_MODULES:
        errors.append(f"ActiveGeometry modules {found_mods} != expected {EXPECTED_MODULES}")

    for mod in EXPECTED_MODULES:
        src_path = ACT_DIR / f"{mod}.lean"
        chal_path = CHAL_DIR / f"{mod}.lean"
        ax_path = AX_DIR / f"{mod}Ax.lean"
        if not src_path.exists():
            errors.append(f"Missing module: {src_path.name}")
            continue
        code = strip_lean_comments(src_path.read_text(encoding="utf-8"))
        if re.search(r"\b(?:sorry|admit)\b", code):
            errors.append(f"Forbidden sorry/admit found in ActiveGeometry/{mod}.lean")

        thms = re.findall(r"^(?:theorem|lemma)\s+([A-Za-z0-9_.']+)", code, re.M)
        counts[mod] = len(thms)

        if not chal_path.exists():
            errors.append(f"Missing challenge twin: Challenges/{mod}.lean")
        else:
            chal_code = strip_lean_comments(chal_path.read_text(encoding="utf-8"))
            chal_thms = re.findall(r"^(?:theorem|lemma)\s+([A-Za-z0-9_.']+)", chal_code, re.M)
            sorrys = re.findall(r"\bsorry\b", chal_code)
            if chal_thms != thms:
                errors.append(
                    f"Theorem list mismatch between ActiveGeometry/{mod}.lean ({len(thms)}) "
                    f"and Challenges/{mod}.lean ({len(chal_thms)})"
                )
            if len(sorrys) != len(thms):
                errors.append(
                    f"Challenges/{mod}.lean has {len(sorrys)} sorry tokens vs {len(thms)} theorems"
                )

        if not ax_path.exists():
            errors.append(f"Missing axiom check file: axcheck/{mod}Ax.lean")

    # Audit existing axiom logs
    for log in sorted(AX_DIR.glob("*_axioms.log")):
        txt = log.read_text(encoding="utf-8")
        if "sorryAx" in txt:
            errors.append(f"sorryAx present in {log.name}")
        for line in txt.splitlines():
            m = re.search(r"depends on axioms:\s*\[([^\]]*)\]", line)
            if m:
                axioms = {a.strip() for a in m.group(1).split(",") if a.strip()}
                extra = axioms - ALLOWED_AXIOMS
                if extra:
                    errors.append(f"Disallowed axioms {sorted(extra)} in {log.name}: {line}")

    return errors, counts


def run_lake_checks(kernel_dir: pathlib.Path | None) -> list[str]:
    errors: list[str] = []
    env = os.environ.copy()
    elan_bin = pathlib.Path.home() / ".elan" / "bin"
    if elan_bin.exists():
        env["PATH"] = f"{elan_bin}:{env.get('PATH', '')}"

    work_dir = kernel_dir if kernel_dir is not None else LEAN_ROOT
    if kernel_dir is not None:
        targets = [f"ActiveGeometry.{m}" for m in EXPECTED_MODULES]
    else:
        targets = list(EXPECTED_MODULES)

    print(f"Running lake build in {work_dir} for {len(targets)} modules...")
    proc = subprocess.run(["lake", "build", *targets], cwd=work_dir, env=env, capture_output=True, text=True)
    if proc.returncode != 0:
        errors.append(f"lake build failed (exit {proc.returncode}):\n{proc.stdout}\n{proc.stderr}")
        return errors

    if kernel_dir is None and (AX_DIR / "AxiomCheck.lean").exists():
        p = subprocess.run(["lake", "env", "lean", str(AX_DIR / "AxiomCheck.lean")], cwd=work_dir, env=env, capture_output=True, text=True)
        combined = p.stdout + "\n" + p.stderr
        if p.returncode != 0 or "== AXIOM CHECK PASSED" not in combined:
            errors.append(f"AxiomCheck.lean failed (exit {p.returncode}): {combined[:800]}")
        for mod in EXPECTED_MODULES:
            chal_file = CHAL_DIR / f"{mod}.lean"
            pc = subprocess.run(["lake", "env", "lean", str(chal_file)], cwd=work_dir, env=env, capture_output=True, text=True)
            if pc.returncode != 0:
                errors.append(f"Challenges/{mod}.lean failed type-check (exit {pc.returncode}): {(pc.stdout + pc.stderr)[:600]}")
        return errors

    for mod in EXPECTED_MODULES:
        ax_file = AX_DIR / f"{mod}Ax.lean"
        # Check live axioms only for self-contained or synced files
        if kernel_dir is not None:
            # Verify via temporary check against compiled environment
            p = subprocess.run(["lake", "env", "lean", str(ax_file)], cwd=work_dir, env=env, capture_output=True, text=True)
        else:
            p = subprocess.run(["lake", "env", "lean", str(ax_file)], cwd=work_dir, env=env, capture_output=True, text=True)
        combined = p.stdout + "\n" + p.stderr
        if p.returncode != 0:
            errors.append(f"Axiom check failed for {mod}Ax.lean (exit {p.returncode}): {combined[:600]}")
            continue
        if "sorryAx" in combined:
            errors.append(f"sorryAx reported by live Lean for {mod}Ax.lean")
        for line in combined.splitlines():
            m = re.search(r"depends on axioms:\s*\[([^\]]*)\]", line)
            if m:
                axioms = {a.strip() for a in m.group(1).split(",") if a.strip()}
                extra = axioms - ALLOWED_AXIOMS
                if extra:
                    errors.append(f"Live Lean disallowed axioms {sorted(extra)} in {mod}Ax.lean: {line}")

        chal_file = CHAL_DIR / f"{mod}.lean"
        pc = subprocess.run(["lake", "env", "lean", str(chal_file)], cwd=work_dir, env=env, capture_output=True, text=True)
        if pc.returncode != 0:
            errors.append(f"Challenges/{mod}.lean failed type-check (exit {pc.returncode}): {(pc.stdout + pc.stderr)[:600]}")

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify Lean 4 downstream modules, axioms, and challenges")
    parser.add_argument("--run-lake", action="store_true", help="Also run live lake build, axiom checks, and challenge checks")
    parser.add_argument("--kernel-dir", type=pathlib.Path, default=None, help="Optional pre-built kernel lean directory")
    args = parser.parse_args()

    errors, counts = check_static_invariants()
    if not errors and args.run_lake:
        errors.extend(run_lake_checks(args.kernel_dir))

    if errors:
        print("[FAIL] Lean verification failed:")
        for e in errors:
            print(f"  - {e}")
        return 1

    total = sum(counts.values())
    mode = "static + live Lake build/axiom/challenge checks" if args.run_lake else "static + axiom-log audit"
    print(f"[PASS] Lean verification clean ({len(counts)} modules, {total} theorems, exact Challenges parity; {mode})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
