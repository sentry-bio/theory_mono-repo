#!/usr/bin/env python3
"""Automated consistency auditor for LEDGER.md (Artifact 3: Master Epistemic Ledger).

Verifies zero drift between:
  1. LEDGER.md formal declarations & lean-modules/ActiveGeometry/*.lean
  2. lean-modules/axcheck/*_axioms.log (zero sorryAx, standard axioms only)
  3. registrations/README.md (all 31 verdict rows accounted for in LEDGER.md)
  4. brf2026/BRF2026_spec_sheet.tex (all 9 BRF2026 components present in LEDGER.md)
  5. Local file paths referenced in LEDGER.md

Usage:
    python3 build/check_ledger.py
"""
from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LEDGER = ROOT / "LEDGER.md"
REG_README = ROOT / "registrations" / "README.md"
BRF_TEX = ROOT / "brf2026" / "BRF2026_spec_sheet.tex"
LEAN_DIR = ROOT / "lean-modules" / "ActiveGeometry"
AX_DIR = ROOT / "lean-modules" / "axcheck"
CL_LEAN_DIR = ROOT / "lean-closed-loop" / "ClosedLoop"
CL_AX_DIR = ROOT / "lean-closed-loop" / "axcheck"
RC_LEAN_DIR = ROOT / "lean-reading-ceiling"
RC_AX_DIR = ROOT / "lean-reading-ceiling" / "axcheck"

ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
KERNEL_MODULES = {"Packing.lean", "Constrained.lean", "Balloon.lean", "Capacity.lean", "StateEquation.lean"}


def check_axioms() -> list[str]:
    errors: list[str] = []
    logs = (
        sorted(AX_DIR.glob("*_axioms.log"))
        + (sorted(CL_AX_DIR.glob("*_axioms.log")) if CL_AX_DIR.exists() else [])
        + (sorted(RC_AX_DIR.glob("*_axioms.log")) if RC_AX_DIR.exists() else [])
    )
    if not logs:
        return ["No *_axioms.log files found in lean-modules/axcheck/, lean-closed-loop/axcheck/, or lean-reading-ceiling/axcheck/"]
    if CL_LEAN_DIR.exists() and not (CL_AX_DIR / "ClosedLoop_axioms.log").exists():
        errors.append("Missing lean-closed-loop/axcheck/ClosedLoop_axioms.log")
    if RC_LEAN_DIR.exists() and not (RC_AX_DIR / "ReadingCeiling_axioms.log").exists():
        errors.append("Missing lean-reading-ceiling/axcheck/ReadingCeiling_axioms.log")
    for log in logs:
        txt = log.read_text(encoding="utf-8")
        if "sorryAx" in txt:
            errors.append(f"sorryAx detected in {log.relative_to(ROOT)}")
        for line in txt.splitlines():
            m = re.search(r"depends on axioms:\s*\[([^\]]*)\]", line)
            if m:
                axioms = {a.strip() for a in m.group(1).split(",") if a.strip()}
                extra = axioms - ALLOWED_AXIOMS
                if extra:
                    errors.append(f"Non-standard axioms {sorted(extra)} in {log.relative_to(ROOT)}: {line}")
    return errors


def check_lean_modules(ledger_text: str) -> list[str]:
    errors: list[str] = []
    # Every .lean module in lean-modules/ActiveGeometry/, lean-closed-loop/ClosedLoop/, and lean-reading-ceiling/ must appear in LEDGER.md
    for label, d in [("ActiveGeometry", LEAN_DIR), ("ClosedLoop", CL_LEAN_DIR), ("ReadingCeiling", RC_LEAN_DIR)]:
        if not d.exists():
            continue
        for p in sorted(d.glob("*.lean")):
            if p.name.endswith("Ax.lean"):
                continue
            if p.name not in ledger_text:
                errors.append(f"{label} module {p.name} missing from LEDGER.md")
    # Every explicit path referenced in LEDGER.md must exist
    for rel in sorted(set(re.findall(r"`((?:lean-modules|lean-closed-loop|lean-reading-ceiling|registrations|docs)/[A-Za-z0-9_./-]+)`", ledger_text))):
        if not (ROOT / rel).exists():
            errors.append(f"Referenced path missing on disk: {rel}")
    return errors


def check_registrations(ledger_text: str) -> list[str]:
    errors: list[str] = []
    reg_text = REG_README.read_text(encoding="utf-8")
    # Extract expected verdict rows from registrations/README.md (excluding the — operating direction row)
    expected_ids: list[str] = []
    for line in reg_text.splitlines():
        m = re.match(r"^\|\s*([0-9]+[ab]?(?:–[0-9]+)?)\s*\|", line)
        if not m:
            continue
        tok = m.group(1)
        if tok == "05–06":
            expected_ids.extend(["05", "06"])
        elif tok == "25":
            # Sequence row 25 in registrations/README.md is PREREG23b
            expected_ids.append("23b")
        elif tok == "26":
            expected_ids.append("25")
        elif tok == "27":
            expected_ids.append("26")
        elif tok == "28":
            expected_ids.append("27")
        else:
            expected_ids.append(tok)

    ledger_ids = re.findall(r"^\|\s*\d+\s*\|\s*`([0-9]+[ab]?)`\s*\|", ledger_text, flags=re.MULTILINE)
    if len(ledger_ids) != 31:
        errors.append(f"Expected 31 empirical rows in LEDGER.md Part II, found {len(ledger_ids)}")
    missing = [i for i in expected_ids if i not in ledger_ids]
    extra = [i for i in ledger_ids if i not in expected_ids]
    if missing:
        errors.append(f"Registrations in registrations/README.md missing from LEDGER.md: {missing}")
    if extra:
        errors.append(f"Unexpected registration IDs in LEDGER.md: {extra}")
    return errors


def check_brf_components(ledger_text: str) -> list[str]:
    errors: list[str] = []
    brf_text = BRF_TEX.read_text(encoding="utf-8")
    expected_components = [
        "Base map",
        "Containment",
        "Backbone",
        "Witness",
        "Sextant",
        "Conformal gate",
        "Novelty",
        "Chimera",
        "Audit",
    ]
    for comp in expected_components:
        if comp not in brf_text:
            errors.append(f"BRF2026 component '{comp}' missing from BRF2026_spec_sheet.tex")
        if f"**{comp}**" not in ledger_text:
            errors.append(f"BRF2026 component '**{comp}**' missing from LEDGER.md Part III")
    return errors


def main() -> int:
    if not LEDGER.exists():
        print("FAIL: LEDGER.md not found", file=sys.stderr)
        return 1
    ledger_text = LEDGER.read_text(encoding="utf-8")

    checks = [
        ("Axiom logs (zero sorryAx, standard axioms only)", check_axioms()),
        ("Lean modules & referenced paths", check_lean_modules(ledger_text)),
        ("Pre-registered empirical rows (31 rows)", check_registrations(ledger_text)),
        ("BRF2026 datum components (9 bands)", check_brf_components(ledger_text)),
    ]

    all_ok = True
    for label, errs in checks:
        if errs:
            all_ok = False
            print(f"[FAIL] {label}")
            for e in errs:
                print(f"       - {e}")
        else:
            print(f"[PASS] {label}")

    if all_ok:
        ax_count = (
            len(list(AX_DIR.glob("*_axioms.log")))
            + (len(list(CL_AX_DIR.glob("*_axioms.log"))) if CL_AX_DIR.exists() else 0)
            + (len(list(RC_AX_DIR.glob("*_axioms.log"))) if RC_AX_DIR.exists() else 0)
        )
        lean_count = len([p for p in LEAN_DIR.glob("*.lean") if not p.name.endswith("Ax.lean")])
        cl_count = len(list(CL_LEAN_DIR.glob("*.lean"))) if CL_LEAN_DIR.exists() else 0
        rc_count = len(list(RC_LEAN_DIR.glob("*.lean"))) if RC_LEAN_DIR.exists() else 0
        print(
            f"\nLEDGER AUDIT CLEAN: {lean_count + cl_count + rc_count} Lean modules "
            f"({lean_count} foundations + {cl_count} closed-loop + {rc_count} reading-ceiling), "
            f"{ax_count} axiom logs, 31 empirical rows, 9 BRF2026 bands verified."
        )
        return 0
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
