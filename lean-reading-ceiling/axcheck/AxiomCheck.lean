/-
  Axiom check for every module in ReadingCeilingModules
  =====================================================

  Mirrors `lean-modules/axcheck/AxiomCheck.lean` and `lean-closed-loop/axcheck/AxiomCheck.lean`:
  imports all nine modules and checks that every declaration depends strictly on the three
  standard axioms `{propext, Classical.choice, Quot.sound}` with zero `sorryAx`.
-/
import ReadingCeiling
import RoomReadingBranching
import NoisyReader
import CladeWeld
import EqualInput
import QLetter
import Memory
import MemoryDepth
import Certificate
import Lean

namespace ReadingCeilingAxiomCheck

open Lean Elab Command

def checkedModules : List Name := [
  `ReadingCeiling,
  `RoomReadingBranching,
  `NoisyReader,
  `CladeWeld,
  `EqualInput,
  `QLetter,
  `Memory,
  `MemoryDepth,
  `Certificate
]

def permittedAxioms : List Name := [``propext, ``Classical.choice, ``Quot.sound]

def moduleConstants (env : Environment) (mod : Name) : Except String (Array ConstantInfo) :=
  match env.getModuleIdx? mod with
  | none => .error s!"module {mod} is not imported"
  | some idx => .ok (env.header.moduleData[idx]!.constants)

def isAuxiliary (n : Name) : Bool :=
  n.isInternalDetail || n.isInternal

def check : CommandElabM Unit := do
  let env ← getEnv
  let mut failures : Array (Name × Array Name) := #[]
  let mut nTheorems := 0
  let mut nChecked := 0
  for mod in checkedModules do
    let consts ← match moduleConstants env mod with
      | .ok cs => pure cs
      | .error e => throwError e
    IO.println s!"== {mod}: {consts.size} declarations"
    for info in consts do
      let n := info.name
      let axioms ← collectAxioms n
      nChecked := nChecked + 1
      if info.isTheorem && !isAuxiliary n then
        nTheorems := nTheorems + 1
        IO.println s!"'{n}' depends on axioms: {axioms.toList}"
      let forbidden := axioms.filter fun a => !permittedAxioms.contains a
      if !forbidden.isEmpty then
        failures := failures.push (n, forbidden)
  IO.println s!"== checked {nChecked} declarations in {checkedModules.length} modules; \
    {nTheorems} theorems printed; permitted axioms {permittedAxioms}"
  if failures.isEmpty then
    IO.println "== AXIOM CHECK PASSED"
  else
    for (n, ax) in failures do
      IO.println s!"FORBIDDEN AXIOM: '{n}' depends on {ax.toList}"
    throwError "axiom check failed: {failures.size} declaration(s) depend on an axiom outside {permittedAxioms}"

end ReadingCeilingAxiomCheck

run_cmd ReadingCeilingAxiomCheck.check
