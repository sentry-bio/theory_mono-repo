#!/usr/bin/env python3
"""Public-repository boundary & secret hygiene guard (CLAUDE.md Section: Public Invariants).

Scans active public documentation, contract files, scripts, and CI configuration to ensure
no private implementation infrastructure, internal server paths, proprietary serving/billing
details, or credential patterns leak into public `theory_mono-repo`.

Historical archival/provenance files (frozen registrations, run logs, legacy compile_remote.sh,
historical integration logs) are listed explicitly in ALLOWLIST_PREFIXES so old provenance is
never silently rewritten while all active contract/governance/gateway files stay strictly clean.

Usage:
    python3 build/check_public_boundary.py
"""
from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

FORBIDDEN_PATTERNS = [
    ("private server path (/zfs_raid)", re.compile(r"/zfs_raid")),
    ("private server path (/fast/)", re.compile(r"/fast/")),
    ("private API hostname", re.compile(r"api\.biosphereatlas\.com")),
    ("proprietary model file", re.compile(r"model_v15_5")),
    ("private cloud manual reference", re.compile(r"CLOUD_MANUAL\.md")),
    ("AWS/GitHub/Bearer secret pattern", re.compile(r"(?:AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|sk-[A-Za-z0-9]{32,})")),
    ("local macOS home path (/Users/)", re.compile(r"/Users/[A-Za-z0-9_.-]+")),
]

# Active public contract/governance/gateway surfaces that MUST be 100% clean
SCAN_TARGETS = [
    "README.md",
    "CLAUDE.md",
    "GOVERNANCE.md",
    "LEDGER.md",
    "bands.yaml",
    "STATUS.md",
    "status.json",
    "CITATION.cff",
    ".zenodo.json",
    "LICENSES.md",
    "LICENSE",
    "LICENSE-docs",
    "LICENSE-sa",
    "brf2026/BRF2026_spec_sheet.tex",
    "docs/PAPER_III_BLUEPRINT.md",
    "docs/BIOLOGY_DICTIONARY.md",
    "docs/RELEASE_CHECKLIST.md",
    "docs/LEAN_XREF.md",
    "paper1/addressability_limit_v3.tex",
    "paper2/paper2_v6.tex",
    "paper2/paper2_supplement_v6.tex",
    "registrations/PREREG28_frozen_basemap_and_two_layer_reading.md",
    "registrations/RESULTS_PREREG28.md",
    "registrations/drafts/DRAFT_PREREG34_r232_lead_and_certificate.md",
    "tools/ci_all_lean.sh",
    "figures/make_v4_figures.py",
    "figures/make_p2_theory_figures.py",
    "figures/make_p2_distance_curve.py",
    "lean-closed-loop/README.md",
    "lean-closed-loop/lakefile.toml",
    "lean-closed-loop/ci.sh",
    "lean-reading-ceiling/README.md",
    "lean-reading-ceiling/lakefile.toml",
    "lean-reading-ceiling/ci.sh",
    "calibration/README.md",
    "calibration/run_calibration.py",
    "guide/index.html",
    "figures/graphical_abstract.py",
    "figures/phase_diagram.py",
    "lean-modules/lakefile.toml",
    "lean-modules/verify_ci.py",
    "build/check_ledger.py",
    "build/check_bands.py",
    "build/check_record.py",
    "build/check_lean_xref.py",
    ".github/workflows/ci.yml",
]


def main() -> int:
    findings: list[str] = []
    scanned = 0
    for rel in SCAN_TARGETS:
        p = ROOT / rel
        if not p.exists():
            continue
        scanned += 1
        text = p.read_text(encoding="utf-8", errors="ignore")
        for lineno, line in enumerate(text.splitlines(), start=1):
            for label, pat in FORBIDDEN_PATTERNS:
                if pat.search(line):
                    findings.append(f"{rel}:{lineno}: matched forbidden {label}")

    if findings:
        print("[FAIL] Public-repository boundary check failed:")
        for f in findings:
            print(f"  - {f}")
        return 1

    print(f"[PASS] Public-repository boundary clean ({scanned} active public files scanned, 0 leaks)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
