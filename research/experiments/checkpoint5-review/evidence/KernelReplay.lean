import LeanChecker

open Lean

unsafe def checkpointReplay : IO Unit := do
  initSearchPath (← findSysroot)
  for moduleName in [
    `IndependentArch.Allocation.Basic, `IndependentArch.Allocation.Theorems,
    `IndependentArch.Allocation.StockTheorems, `IndependentArch.Schedule.Basic,
    `IndependentArch.Schedule.Lists, `IndependentArch.Schedule.Theorems,
    `IndependentArch.Schedule.Privacy, `IndependentArch.Benchmark.Data,
    `IndependentArch.Benchmark.Traces, `IndependentArch.Benchmark.Information,
    `IndependentArch] do
    replayFromImports moduleName
    IO.println s!"replayed {moduleName}"

#eval checkpointReplay
