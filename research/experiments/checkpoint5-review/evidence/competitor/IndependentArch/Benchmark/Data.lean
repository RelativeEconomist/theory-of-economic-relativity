/-
Benchmark-specific data (proposal §2.2 E1). Kept separate from the general
allocation proofs. Milestone 1 contains only the population, the priority
list, and the §4 "stock-1 alternatives" evaluations; no schedules or receipts.
-/
import IndependentArch.Allocation.Theorems

namespace IndependentArch.Benchmark

open IndependentArch.Allocation

/-- E1: two requesters. -/
inductive Requester
  | A
  | B
  deriving DecidableEq, Repr

open Requester

/-- E1: priority `[A, B]`. -/
def priority : List Requester := [A, B]

theorem priority_nodup : priority.Nodup := by decide

theorem priority_covers : ∀ i, i ∈ priority := by
  intro i; cases i <;> decide

/-- A request profile `(a, b)`. -/
def profile (a b : ℕ) : Requester → ℕ
  | A => a
  | B => b

/-- §4 derived checks: stock-1 alternatives. -/
theorem stock_one_A_alone :
    serial priority 1 (profile 1 0) A = 1 ∧ serial priority 1 (profile 1 0) B = 0 := by
  decide

theorem stock_one_B_alone :
    serial priority 1 (profile 0 1) A = 0 ∧ serial priority 1 (profile 0 1) B = 1 := by
  decide

theorem stock_one_both :
    serial priority 1 (profile 1 1) A = 1 ∧ serial priority 1 (profile 1 1) B = 0 := by
  decide

end IndependentArch.Benchmark
