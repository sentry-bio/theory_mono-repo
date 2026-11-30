import Lake
open Lake DSL

/-
  Standalone Lake build for the 11 downstream ActiveGeometry modules (Task T1).

  Depends on the MIT Lean 4 kernel (`sentry-bio/addressability-limit`) at pinned commit
  `97e31280b726dcd5deea2f0b56b3e691508fd471` (which pins Mathlib `51c80a99cdb5`).

  Default build (`lake build`) compiles only `ActiveGeometryDownstream` (178 theorems,
  zero `sorry`, standard axioms `[propext, Classical.choice, Quot.sound]`).
  `lake build Challenges` builds the statement-only challenge twins (deliberate `sorry`).
-/

package «ActiveGeometryDownstream» where
  leanOptions := #[
    ⟨`pp.unicode.fun, true⟩,
    ⟨`autoImplicit, false⟩
  ]

require «ActiveGeometry» from git
  "https://github.com/sentry-bio/addressability-limit.git" @ "97e31280b726dcd5deea2f0b56b3e691508fd471" / "theory/lean"

@[default_target]
lean_lib «ActiveGeometryDownstream» where
  srcDir := "."
  roots := #[
    `ActiveGeometry.AuditFactors,
    `ActiveGeometry.BalloonCapacity,
    `ActiveGeometry.BalloonPacking,
    `ActiveGeometry.CausalSeparation,
    `ActiveGeometry.ClockUniversality,
    `ActiveGeometry.CoarseConverse,
    `ActiveGeometry.Heredity,
    `ActiveGeometry.Persistent,
    `ActiveGeometry.RateTail,
    `ActiveGeometry.Rigidity,
    `ActiveGeometry.Window
  ]

lean_lib «Challenges» where
  srcDir := "."
  globs := #[.andSubmodules `Challenges]
