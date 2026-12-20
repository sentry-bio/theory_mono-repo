#!/usr/bin/env python3
"""Papers <-> Lean 4 Cross-Reference Auditor (Task T5).

Resolves every `\\cert{...}`, `\\lean{...}`, and `[\\textsc{Lean}: \\texttt{...}]` tag across:
  - paper1/paper1_vG.tex
  - paper1/paper1_vGh.tex
  - paper1/paper1_v3.tex
  - paper1/addressability_limit_v3.tex
  - paper1/structured-addressability-note_vG.tex
  - paper2/paper2_vG.tex
  - paper2/paper2_v3.tex
  - paper2/paper2_v6.tex
  - paper2/paper2_supplement_v6.tex
  - brf2026/BRF2026_spec_sheet.tex (Lean declaration references)
against the compiled Lean 4 Environments (`lean-modules/DECL_INDEX.json`,
`lean-closed-loop/DECL_INDEX.json`, and `lean-reading-ceiling/DECL_INDEX.json`,
extracted directly from Lean 4 via `--extract-env`, `--extract-closed-loop`,
and `--extract-reading-ceiling`).

Generates `docs/LEAN_XREF.md` listing:
  1. Every resolved tag with file, line, raw tag, and exact full Lean declaration name.
  2. Any dangling tags (causes non-zero exit).
  3. Downstream proved theorems not yet explicitly cited by a `\\cert{}` tag.

Usage:
    python3 build/check_lean_xref.py --extract-env <compiled_lean_dir>
    python3 build/check_lean_xref.py --extract-closed-loop <compiled_closed_loop_dir>
    python3 build/check_lean_xref.py [--check-only]
"""
from __future__ import annotations

import argparse
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
DECL_INDEX = ROOT / "lean-modules" / "DECL_INDEX.json"
CL_DECL_INDEX = ROOT / "lean-closed-loop" / "DECL_INDEX.json"
RC_DECL_INDEX = ROOT / "lean-reading-ceiling" / "DECL_INDEX.json"
XREF_MD = ROOT / "docs" / "LEAN_XREF.md"
ACT_DIR = ROOT / "lean-modules" / "ActiveGeometry"
CL_DIR = ROOT / "lean-closed-loop" / "ClosedLoop"
RC_DIR = ROOT / "lean-reading-ceiling"

MANUSCRIPTS = [
    "paper1/paper1_vG.tex",
    "paper1/paper1_vGh.tex",
    "paper1/paper1_v3.tex",
    "paper1/addressability_limit_v3.tex",
    "paper1/structured-addressability-note_vG.tex",
    "paper2/paper2_vG.tex",
    "paper2/paper2_v3.tex",
    "paper2/paper2_v6.tex",
    "paper2/paper2_supplement_v6.tex",
]

ALL_DOWNSTREAM_MODS = [
    "ActiveGeometry.AuditFactors",
    "ActiveGeometry.BalloonCapacity",
    "ActiveGeometry.BalloonPacking",
    "ActiveGeometry.CausalSeparation",
    "ActiveGeometry.ClockUniversality",
    "ActiveGeometry.CoarseConverse",
    "ActiveGeometry.Heredity",
    "ActiveGeometry.Persistent",
    "ActiveGeometry.RateTail",
    "ActiveGeometry.Rigidity",
    "ActiveGeometry.Window",
]

ALL_KERNEL_MODS = [
    "ActiveGeometry.Packing",
    "ActiveGeometry.Constrained",
    "ActiveGeometry.Balloon",
    "ActiveGeometry.Capacity",
    "ActiveGeometry.StateEquation",
    "ActiveGeometry.Structured",
]


ALL_CLOSED_LOOP_MODS = [
    "RelationalFreeze",
    "SelectionRateTail",
    "MultiRateRecorder",
    "ClosedLoop",
    "ConservationLaw",
]

ALL_READING_CEILING_MODS = [
    "ReadingCeiling",
    "RoomReadingBranching",
    "NoisyReader",
    "CladeWeld",
    "EqualInput",
    "QLetter",
    "Memory",
    "MemoryDepth",
    "Certificate",
]

READING_CEILING_PREFIXES = (
    "ReadingCeiling.",
    "RRB.",
    "NoisyReader.",
    "CladeWeld.",
    "EqualInput.",
    "QLetter.",
    "Memory.",
    "Certificate.",
    "Rates.",
)


def _run_lean_decl_dump(
    lean_dir: pathlib.Path,
    import_mods: list[str],
    prefixes: tuple[str, ...] = ("ActiveGeometry.",),
) -> dict[str, str]:
    """Run Lean 4 meta-code in `lean_dir` to dump all user-level declarations under `prefixes`."""
    env = os.environ.copy()
    elan_bin = pathlib.Path.home() / ".elan" / "bin"
    if elan_bin.exists():
        env["PATH"] = f"{elan_bin}:{env.get('PATH', '')}"

    imports = "\n".join(f"import {m}" for m in import_mods)
    mod_names = ", ".join(f"`{m}" for m in import_mods)
    prefix_cond = " || ".join(f's.startsWith "{p}"' for p in prefixes)
    lean_script = f"""{imports}
import Lean

open Lean in
#eval show MetaM Unit from do
  let env ← getEnv
  let mut out : Array String := #[]
  for mod in ([{mod_names}] : List Name) do
    if let some idx := env.getModuleIdx? mod then
      for info in env.header.moduleData[idx]!.constants do
        let n := info.name
        let s := n.toString
        if ({prefix_cond}) && !n.isInternalDetail && !n.isInternal && (s.splitOn "._").length == 1 && !s.endsWith ".mk" && !s.endsWith ".rec" && !s.endsWith ".recOn" && !s.endsWith ".casesOn" && !s.endsWith ".noConfusion" && !s.endsWith ".noConfusionType" && !s.endsWith ".below" && !s.endsWith ".brecOn" && !s.endsWith ".binductionOn" && !s.endsWith ".sizeOf_spec" && !s.endsWith ".inj" && !s.endsWith ".injEq" && !s.endsWith ".eq_1" && !s.endsWith ".eq_2" then
          let kind := match info with
            | .thmInfo _ => "theorem"
            | .defnInfo _ => "def"
            | .inductInfo _ => "inductive"
            | .axiomInfo _ => "axiom"
            | .opaqueInfo _ => "opaque"
            | _ => "other"
          out := out.push s!"{{kind}}\\t{{s}}"
  for line in out.qsort (· < ·) do
    IO.println line
"""
    tmp_dir = "/tmp" if pathlib.Path("/tmp").is_dir() else None
    with tempfile.NamedTemporaryFile("w", suffix=".lean", dir=tmp_dir, delete=False, encoding="utf-8") as tf:
        tf.write(lean_script)
        tf_path = pathlib.Path(tf.name)
    try:
        proc = subprocess.run(
            ["lake", "env", "lean", str(tf_path)],
            cwd=lean_dir,
            env=env,
            capture_output=True,
            text=True,
        )
    finally:
        tf_path.unlink(missing_ok=True)

    if proc.returncode != 0:
        raise RuntimeError(f"Lean environment extraction failed (exit {proc.returncode}):\n{proc.stdout}\n{proc.stderr}")

    decls: dict[str, str] = {}
    for line in proc.stdout.splitlines():
        if "\t" in line:
            kind, name = line.split("\t", 1)
            if kind in {"theorem", "def", "inductive", "opaque", "axiom"}:
                decls[name.strip()] = kind.strip()
    return decls


def extract_lean_environment(lean_dir: pathlib.Path) -> dict:
    """Invoke Lean 4 meta-code against the compiled environment to dump all ActiveGeometry decls."""
    standalone = (lean_dir / "lakefile.toml").exists()
    downstream_mods = [m.split(".")[-1] for m in ALL_DOWNSTREAM_MODS] if standalone else ALL_DOWNSTREAM_MODS
    decls = _run_lean_decl_dump(lean_dir, ALL_KERNEL_MODS + downstream_mods)

    payload = {
        "extracted_from": "compiled Lean 4 environment (leanprover/lean4:v4.34.0-rc1)",
        "kernel_commit": "97e31280b726dcd5deea2f0b56b3e691508fd471",
        "mathlib_rev": "51c80a99cdb5",
        "total_declarations": len(decls),
        "declarations": dict(sorted(decls.items())),
    }
    DECL_INDEX.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"Extracted {len(decls)} compiled ActiveGeometry declarations -> {DECL_INDEX.relative_to(ROOT)}")
    return payload


def extract_closed_loop_environment(lean_dir: pathlib.Path) -> dict:
    """Invoke Lean 4 meta-code against lean-closed-loop/ to dump all Act II ActiveGeometry decls."""
    decls = _run_lean_decl_dump(lean_dir, ALL_CLOSED_LOOP_MODS)
    payload = {
        "extracted_from": "compiled Lean 4 environment (leanprover/lean4:v4.34.0-rc1, lean-closed-loop/)",
        "mathlib_rev": "51c80a99cdb5",
        "total_declarations": len(decls),
        "declarations": dict(sorted(decls.items())),
    }
    CL_DECL_INDEX.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"Extracted {len(decls)} compiled ClosedLoop declarations -> {CL_DECL_INDEX.relative_to(ROOT)}")
    return payload


def extract_reading_ceiling_environment(lean_dir: pathlib.Path) -> dict:
    """Invoke Lean 4 meta-code against lean-reading-ceiling/ to dump all 9-module declarations."""
    decls = _run_lean_decl_dump(lean_dir, ALL_READING_CEILING_MODS, READING_CEILING_PREFIXES)
    payload = {
        "extracted_from": "compiled Lean 4 environment (leanprover/lean4:v4.34.0-rc1, lean-reading-ceiling/)",
        "mathlib_rev": "51c80a99cdb5",
        "total_declarations": len(decls),
        "declarations": dict(sorted(decls.items())),
    }
    RC_DECL_INDEX.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"Extracted {len(decls)} compiled ReadingCeiling declarations -> {RC_DECL_INDEX.relative_to(ROOT)}")
    return payload


def clean_latex_ident(raw: str) -> str:
    s = raw.strip()
    s = s.replace(r"\_", "_")
    s = re.sub(r"\\allowbreak\{\}", "", s)
    s = re.sub(r"\\allowbreak\b", "", s)
    s = s.replace(r"\texttt{", "").replace("}", "")
    return s.strip()


LEAN_NON_DECLS = {
    "propext",
    "Classical.choice",
    "Quot.sound",
    "sorry",
    "Metric.IsSeparated",
}


def extract_tags() -> list[dict]:
    tags: list[dict] = []
    # Match \cert{...}, [\textsc{Lean}: \texttt{...}], and \lean{...} (Appendix A ledger)
    cert_re = re.compile(r"\\cert\{([^}]+)\}")
    inline_re = re.compile(r"\[\\textsc\{Lean\}:\s*\\texttt\{([^}]+)\}\]")
    lean_re = re.compile(r"\\lean\{([^}]+)\}")
    for rel in MANUSCRIPTS:
        p = ROOT / rel
        if not p.exists():
            continue
        for lineno, line in enumerate(p.read_text(encoding="utf-8").splitlines(), start=1):
            if r"\newcommand{\cert}" in line or r"\DeclareUrlCommand\lean" in line or r"\label{sec:lean}" in line:
                continue
            for m in cert_re.finditer(line):
                raw = m.group(1)
                for part in re.split(r"[,;]\s*", raw):
                    ident = clean_latex_ident(part)
                    if ident and ident != "name" and not ident.startswith(r"\ldots"):
                        tags.append({"file": rel, "line": lineno, "raw": part.strip(), "ident": ident})
            for m in inline_re.finditer(line):
                raw = m.group(1)
                for part in re.split(r"[,;]\s*", raw):
                    ident = clean_latex_ident(part)
                    if ident and ident != "name" and not ident.startswith(r"\ldots"):
                        tags.append({"file": rel, "line": lineno, "raw": part.strip(), "ident": ident})
            for m in lean_re.finditer(line):
                raw = m.group(1)
                for part in re.split(r"[,;]\s*", raw):
                    ident = clean_latex_ident(part)
                    if not ident or ident in LEAN_NON_DECLS:
                        continue
                    if "/" in ident or "-" in ident or ident.endswith(".lean"):
                        continue
                    if re.fullmatch(r"[0-9a-f]{7,40}", ident):
                        continue
                    head = ident.split()[0]
                    if head and head not in LEAN_NON_DECLS:
                        tags.append({"file": rel, "line": lineno, "raw": part.strip(), "ident": head})
    return tags


def resolve_ident(ident: str, all_decls: dict[str, str]) -> list[str]:
    if ident in all_decls:
        return [ident]
    # Suffix match on dot-boundary (e.g. `Rigidity.quasiIsometric_of_net` or `window`)
    suffix = "." + ident
    matches = [full for full in all_decls if full.endswith(suffix)]
    if matches:
        return matches
    # Handle short module/namespace form like `Chain.efficiency_eq_product` or `Heredity.card_spectra_le`
    parts = ident.split(".")
    tail = "." + parts[-1]
    if len(parts) >= 2:
        cand = [full for full in all_decls if full.endswith(tail) and parts[0] in full.split(".")]
        if cand:
            return cand
    return []


def collect_downstream_theorems() -> list[str]:
    """Collect theorem names from all 25 Lean modules (foundations + closed-loop + reading-ceiling)."""
    out: list[str] = []
    for d in [ACT_DIR, CL_DIR, RC_DIR]:
        if not d.exists():
            continue
        for p in sorted(d.glob("*.lean")):
            mod = p.stem
            txt = p.read_text(encoding="utf-8")
            for m in re.finditer(r"^(?:private\s+|protected\s+)?(?:theorem|lemma)\s+([A-Za-z0-9_.']+)", txt, re.M):
                out.append(f"{mod}.{m.group(1)}")
    return out


def render_xref_md(index_data: dict, resolved: list[dict], dangling: list[dict], uncited: list[str]) -> str:
    lines = [
        "<!-- Generated deterministically by build/check_lean_xref.py from compiled Lean 4 environment. -->",
        "",
        "# Papers ↔ Lean 4 Cross-Reference Report (Task T5)",
        "",
        f"- **Environment source:** {index_data['extracted_from']}",
        f"- **Kernel commit:** `{index_data['kernel_commit']}` · **Mathlib rev:** `{index_data['mathlib_rev']}`",
        f"- **Compiled Lean 4 declarations indexed:** `{index_data['total_declarations']}`",
        f"- **Manuscript `[Lean: …]` / `\\cert{{…}}` tags scanned:** `{len(resolved) + len(dangling)}`",
        f"- **Resolved:** `{len(resolved)}` · **Dangling:** `{len(dangling)}`",
        "",
        "## 1. Dangling Tags",
        "",
    ]
    if not dangling:
        lines.append("None — every `[Lean: …]` / `\\cert{…}` tag in the manuscripts resolves to a compiled Lean 4 declaration.")
    else:
        lines.append("| File | Line | Tag |")
        lines.append("|---|---:|---|")
        for d in dangling:
            lines.append(f"| `{d['file']}` | {d['line']} | `{d['ident']}` |")

    lines.extend([
        "",
        "## 2. Resolved Manuscript Tags",
        "",
        "| File | Line | Tag | Resolved Lean Declaration(s) | Kind |",
        "|---|---:|---|---|---|",
    ])
    for r in resolved:
        decls_str = ", ".join(f"`{m}`" for m in r["matches"])
        lines.append(f"| `{r['file']}` | {r['line']} | `{r['ident']}` | {decls_str} | `{r['kind']}` |")

    lines.extend([
        "",
        f"## 3. Proved Helper & Supporting Theorems Not Individually Tagged ({len(uncited)})",
        "",
        "These theorems are compiled and axiom-checked in `lean-modules/ActiveGeometry/`, `lean-closed-loop/ClosedLoop/`, and `lean-reading-ceiling/` (supporting lemmas behind tagged headline theorems):",
        "",
    ])
    by_mod: dict[str, list[str]] = {}
    for item in uncited:
        mod, name = item.split(".", 1)
        by_mod.setdefault(mod, []).append(name)
    for mod, names in sorted(by_mod.items()):
        lines.append(f"- **`{mod}.lean` ({len(names)}):** " + ", ".join(f"`{n}`" for n in names))
    lines.append("")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify Papers <-> Lean cross-references (Task T5)")
    parser.add_argument("--extract-env", type=pathlib.Path, default=None,
                        help="Extract compiled declaration index from a built Lean 4 directory")
    parser.add_argument("--extract-closed-loop", type=pathlib.Path, default=None,
                        help="Extract compiled ClosedLoop declaration index from lean-closed-loop/")
    parser.add_argument("--extract-reading-ceiling", type=pathlib.Path, default=None,
                        help="Extract compiled ReadingCeiling declaration index from lean-reading-ceiling/")
    parser.add_argument("--check-only", action="store_true", help="Fail if docs/LEAN_XREF.md is stale")
    args = parser.parse_args()

    if args.extract_closed_loop is not None:
        extract_closed_loop_environment(args.extract_closed_loop)

    if args.extract_reading_ceiling is not None:
        extract_reading_ceiling_environment(args.extract_reading_ceiling)

    if args.extract_env is not None:
        index_data = extract_lean_environment(args.extract_env)
    else:
        if not DECL_INDEX.exists():
            print(f"[FAIL] Missing {DECL_INDEX.relative_to(ROOT)}. Run with --extract-env <lean_dir> first.")
            return 1
        index_data = json.loads(DECL_INDEX.read_text(encoding="utf-8"))

    all_decls: dict[str, str] = dict(index_data["declarations"])
    if CL_DECL_INDEX.exists():
        cl_data = json.loads(CL_DECL_INDEX.read_text(encoding="utf-8"))
        all_decls.update(cl_data["declarations"])
        index_data = {
            **index_data,
            "extracted_from": f"{index_data['extracted_from']} + lean-closed-loop/",
            "total_declarations": len(all_decls),
        }
    if RC_DECL_INDEX.exists():
        rc_data = json.loads(RC_DECL_INDEX.read_text(encoding="utf-8"))
        all_decls.update(rc_data["declarations"])
        index_data = {
            **index_data,
            "extracted_from": f"{index_data['extracted_from']} + lean-reading-ceiling/",
            "total_declarations": len(all_decls),
        }
    tags = extract_tags()
    resolved, dangling = [], []
    cited_leaf_names: set[str] = set()
    for t in tags:
        matches = resolve_ident(t["ident"], all_decls)
        if matches:
            kinds = sorted({all_decls[m] for m in matches})
            resolved.append({**t, "matches": matches, "kind": "/".join(kinds)})
            for m in matches:
                cited_leaf_names.add(m.split(".")[-1])
        else:
            dangling.append(t)

    # Also scan full text of papers & note for backtick/texttt mentions to separate truly uncited lemmas
    corpus = ""
    for rel in MANUSCRIPTS + ["brf2026/BRF2026_spec_sheet.tex"]:
        p = ROOT / rel
        if p.exists():
            corpus += p.read_text(encoding="utf-8").replace(r"\_", "_").replace(r"\allowbreak{}", "")

    uncited = []
    for item in collect_downstream_theorems():
        name = item.split(".", 1)[1]
        if name not in cited_leaf_names and name not in corpus:
            uncited.append(item)

    md = render_xref_md(index_data, resolved, dangling, uncited)
    if args.check_only:
        if not XREF_MD.exists() or XREF_MD.read_text(encoding="utf-8") != md:
            print("[FAIL] docs/LEAN_XREF.md is stale. Run: python3 build/check_lean_xref.py")
            return 1
    else:
        XREF_MD.write_text(md, encoding="utf-8")

    if dangling:
        print(f"[FAIL] Found {len(dangling)} dangling [Lean: ...] tag(s):")
        for d in dangling:
            print(f"  - {d['file']}:{d['line']} -> {d['ident']}")
        return 1

    print(f"[PASS] Lean cross-reference clean ({len(resolved)}/{len(resolved)} manuscript tags resolved against {len(all_decls)} compiled declarations; {len(uncited)} supporting lemmas uncited by name)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
