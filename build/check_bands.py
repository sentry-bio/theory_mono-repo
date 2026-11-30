#!/usr/bin/env python3
"""Contract validator and deterministic status-ladder generator for bands.yaml (Task X1).

Checks:
  1. bands.yaml schema integrity (all 9 required BRF2026 bands, required fields, valid evidence kinds).
  2. Every Lean declaration exists in lean-modules/ActiveGeometry/*.lean or the pinned kernel modules.
  3. Every registration path exists on disk.
  4. Optional reconciliation with an implementation bands.lock.yaml (--lockfile).

Outputs (generated deterministically; never hand-edited):
  - STATUS.md
  - status.json

Usage:
    python3 build/check_bands.py [--lockfile /path/to/bands.lock.yaml] [--check-only]
"""
from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import re
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
BANDS_YAML = ROOT / "bands.yaml"
LEAN_DIR = ROOT / "lean-modules" / "ActiveGeometry"
DECL_INDEX = ROOT / "lean-modules" / "DECL_INDEX.json"
STATUS_MD = ROOT / "STATUS.md"
STATUS_JSON = ROOT / "status.json"

REQUIRED_BAND_IDS = [
    "base_map",
    "containment",
    "backbone",
    "witness",
    "sextant",
    "gate",
    "novelty",
    "chimera",
    "audit",
]

VALID_EVIDENCE_KINDS = {
    "Proved",
    "Registered",
    "Measured, not registered",
    "Stated",
    "Engineered",
}


def collect_local_lean_decls() -> set[str]:
    """Load real compiled ActiveGeometry declarations from lean-modules/DECL_INDEX.json (with source fallback)."""
    decls: set[str] = set()
    if DECL_INDEX.exists():
        data = json.loads(DECL_INDEX.read_text(encoding="utf-8"))
        for full in data.get("declarations", {}):
            decls.add(full)
            decls.add(full.split(".")[-1])
        return decls
    for p in sorted(LEAN_DIR.glob("*.lean")):
        if p.name.endswith("Ax.lean"):
            continue
        mod = p.stem
        txt = p.read_text(encoding="utf-8")
        ns_matches = re.findall(r"^namespace\s+([A-Za-z0-9_.]+)", txt, re.M)
        namespaces = set(ns_matches) | {f"ActiveGeometry.{mod}", "ActiveGeometry"}
        for m in re.finditer(r"^(?:noncomputable\s+)?(?:theorem|lemma|def|structure|abbrev|inductive)\s+([A-Za-z0-9_.']+)", txt, re.M):
            name = m.group(1)
            decls.add(name)
            decls.add(f"ActiveGeometry.{mod}.{name}")
            for ns in namespaces:
                decls.add(f"{ns}.{name}")
    return decls


def compute_claim_level(rungs: dict[str, str]) -> str:
    """A band's public claim level is the lowest rung reached in order."""
    order = ["licensed", "measured", "read", "conformant", "tested_on_data"]
    reached = "unlicensed"
    for r in order:
        if rungs[r] == "reached":
            reached = r
        else:
            break
    return reached


def validate_and_build(lockfile_path: pathlib.Path | None = None) -> tuple[list[str], dict]:
    errors: list[str] = []
    raw_bytes = BANDS_YAML.read_bytes()
    bands_sha = hashlib.sha256(raw_bytes).hexdigest()
    data = yaml.safe_load(raw_bytes.decode("utf-8"))

    if not isinstance(data, dict) or data.get("schema_version") != 1:
        errors.append("bands.yaml must be a mapping with schema_version: 1")
        return errors, {}

    bands = data.get("bands", [])
    band_ids = [b.get("id") for b in bands]
    if band_ids != REQUIRED_BAND_IDS:
        errors.append(f"Band IDs {band_ids} do not match required {REQUIRED_BAND_IDS}")

    local_decls = collect_local_lean_decls()

    lock_bands: dict[str, dict] = {}
    lock_meta: dict = {}
    if lockfile_path is not None:
        if not lockfile_path.exists():
            errors.append(f"Lockfile not found: {lockfile_path}")
        else:
            lock_data = yaml.safe_load(lockfile_path.read_text(encoding="utf-8"))
            lock_meta = lock_data.get("theory") or lock_data.get("theory_pin") or {}
            pinned_sha = lock_meta.get("bands_yaml_sha256") or lock_meta.get("bands_sha256")
            if pinned_sha and pinned_sha != bands_sha:
                errors.append(
                    f"Lockfile bands_yaml_sha256 mismatch: lock has {pinned_sha}, "
                    f"bands.yaml has {bands_sha}"
                )
            for lb in lock_data.get("bands", []):
                key = lb.get("id") or lb.get("band")
                if key:
                    lock_bands[key] = lb

    status_rows = []
    for b in bands:
        bid = b.get("id", "<missing>")
        for key in (
            "name",
            "what_it_reads",
            "operating_band",
            "licensing_evidence_kind",
            "lean_declarations",
            "paper_sections",
            "measurement_evidence_kind",
            "registrations",
            "ledger_rows",
            "falsifier",
            "falsifier_status",
        ):
            if key not in b:
                errors.append(f"Band '{bid}' missing required field '{key}'")

        for ek_field in ("licensing_evidence_kind", "measurement_evidence_kind"):
            val = b.get(ek_field)
            if val not in VALID_EVIDENCE_KINDS:
                errors.append(f"Band '{bid}' invalid {ek_field}: {val!r}")

        if b.get("falsifier_status") not in {"run", "registered", "not_yet_run"}:
            errors.append(f"Band '{bid}' invalid falsifier_status: {b.get('falsifier_status')!r}")

        for decl in b.get("lean_declarations", []):
            short = decl.split(".")[-1]
            if decl not in local_decls and short not in local_decls:
                errors.append(f"Band '{bid}' Lean declaration not found: {decl}")

        for reg_path in b.get("registrations", []):
            if not (ROOT / reg_path).exists():
                errors.append(f"Band '{bid}' registration file missing: {reg_path}")

        # Compute 5-rung status ladder
        licensed_rung = (
            "reached"
            if b.get("licensing_evidence_kind") == "Proved"
            else "stated_only"
        )
        m_flag = b.get("measured_rung_reached")
        if m_flag is True:
            measured_rung = "reached"
        elif m_flag == "partial":
            measured_rung = "partial"
        else:
            measured_rung = "unregistered"

        if lockfile_path is None:
            read_rung = "awaiting_lockfile"
            conf_rung = "awaiting_lockfile"
            data_rung = "awaiting_lockfile"
        else:
            lb = lock_bands.get(bid, {})
            st = str(lb.get("status", "")).lower()
            has_reader = bool(lb.get("reader")) and st not in {"none", "to-confirm", "proprietary"}
            read_rung = "reached" if has_reader else ("proprietary" if st == "proprietary" else "missing")
            if lb.get("conformance_passed") is True:
                conf_rung = "reached"
            elif lb.get("conformance_test"):
                conf_rung = "defined"
            else:
                conf_rung = "missing"
            fs = str(lb.get("falsifier_status", "")).lower()
            if lb.get("tested_on_data") is True or fs.startswith("run"):
                data_rung = "reached"
            elif fs.startswith("requires") or fs == "registered":
                data_rung = "pending_data"
            else:
                data_rung = "not_run"

        rungs = {
            "licensed": licensed_rung,
            "measured": measured_rung,
            "read": read_rung,
            "conformant": conf_rung,
            "tested_on_data": data_rung,
        }
        status_rows.append({
            "id": bid,
            "name": b["name"],
            "licensing_kind": b["licensing_evidence_kind"],
            "measurement_kind": b["measurement_evidence_kind"],
            "falsifier_status": b["falsifier_status"],
            "rungs": rungs,
            "claim_level": compute_claim_level(rungs),
            "verdict_note": b.get("measured_verdict_note", ""),
            "open_items": b.get("open_items", []),
        })

    payload = {
        "schema_version": data["schema_version"],
        "updated": data["updated"],
        "theory_release_target": data["programme"]["theory_release_target"],
        "datum_edition_id": data["programme"]["datum_edition_id"],
        "basemap_recipe_fingerprint": data["programme"]["basemap_recipe_fingerprint"],
        "bands_yaml_sha256": bands_sha,
        "lockfile_reconciled": lockfile_path is not None,
        "bands": status_rows,
    }
    return errors, payload


def render_status_md(payload: dict) -> str:
    lines = [
        "<!-- Generated deterministically by build/check_bands.py from bands.yaml. Do not edit by hand. -->",
        "",
        "# BRF2026 Band Status Ladder",
        "",
        f"- **Updated:** `{payload['updated']}`",
        f"- **Target theory release:** `{payload['theory_release_target']}`",
        f"- **Datum edition:** `{payload['datum_edition_id']}`",
        f"- **Base map recipe:** `{payload['basemap_recipe_fingerprint']}`",
        f"- **`bands.yaml` SHA-256:** `{payload['bands_yaml_sha256']}`",
        f"- **Implementation lockfile reconciled:** `{'yes' if payload['lockfile_reconciled'] else 'no (theory-side rungs only; pass --lockfile bands.lock.yaml to complete implementation rungs)'}`",
        "",
        "A band's public claim level is the **lowest rung reached** across the five-rung ladder (`licensed` → `measured` → `read` → `conformant` → `tested_on_data`).",
        "",
        "| Band | Licensing kind | Measurement kind | Licensed | Measured | Read | Conformant | Tested on data | Falsifier | Claim level |",
        "|---|---|---|---|---|---|---|---|---|---|",
    ]
    for b in payload["bands"]:
        r = b["rungs"]
        lines.append(
            f"| **{b['name']}** | {b['licensing_kind']} | {b['measurement_kind']} | "
            f"`{r['licensed']}` | `{r['measured']}` | `{r['read']}` | `{r['conformant']}` | `{r['tested_on_data']}` | "
            f"`{b['falsifier_status']}` | **`{b['claim_level']}`** |"
        )

    lines.extend([
        "",
        "## Exact Measurement Notes & Open Items",
        "",
    ])
    for b in payload["bands"]:
        oi = "; ".join(b["open_items"]) if b["open_items"] else "None"
        lines.append(f"- **{b['name']}:** {b['verdict_note']}. *Open items:* {oi}.")
    lines.append("")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate bands.yaml and generate STATUS.md / status.json")
    parser.add_argument("--lockfile", type=pathlib.Path, default=None, help="Optional implementation bands.lock.yaml")
    parser.add_argument("--out-dir", type=pathlib.Path, default=ROOT, help="Output directory for STATUS.md and status.json")
    parser.add_argument("--check-only", action="store_true", help="Fail if STATUS.md or status.json is stale")
    args = parser.parse_args()

    errors, payload = validate_and_build(args.lockfile)
    if errors:
        print("[FAIL] bands.yaml contract check failed:")
        for e in errors:
            print(f"  - {e}")
        return 1

    md_text = render_status_md(payload)
    json_text = json.dumps(payload, indent=2) + "\n"
    out_md = args.out_dir / "STATUS.md"
    out_json = args.out_dir / "status.json"

    if args.check_only:
        stale = []
        if not out_md.exists() or out_md.read_text(encoding="utf-8") != md_text:
            stale.append(str(out_md))
        if not out_json.exists() or out_json.read_text(encoding="utf-8") != json_text:
            stale.append(str(out_json))
        if stale:
            print(f"[FAIL] Generated status files are stale: {', '.join(stale)}. Run: python3 build/check_bands.py")
            return 1
    else:
        out_md.write_text(md_text, encoding="utf-8")
        out_json.write_text(json_text, encoding="utf-8")

    print(f"[PASS] bands.yaml contract valid (9 bands, sha256:{payload['bands_yaml_sha256']})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
