/-
Benchmark instance and trace verification (proposal §1.5 schedules, §2.2
E1–E5, §4 expected records, §5.3 T16). Benchmark data only; the general
theory lives in `IndependentArch.Schedule`.
-/
import IndependentArch.Benchmark.Data
import IndependentArch.Schedule.Theorems

namespace IndependentArch.Benchmark

open IndependentArch.Allocation IndependentArch.Schedule Requester

/-- `true` iff the history contains `rcpt t q` with `q > 0`. -/
def hasPositiveReceipt (t : ℕ) : List Obs → Bool
  | [] => false
  | .rcpt t' q :: h => (decide (t' = t) && decide (0 < q)) || hasPositiveReceipt t h
  | .ownReq _ _ :: h => hasPositiveReceipt t h

theorem hasPositiveReceipt_iff (t : ℕ) (h : List Obs) :
    hasPositiveReceipt t h = true ↔ ∃ q, 0 < q ∧ Obs.rcpt t q ∈ h := by
  induction h with
  | nil => simp [hasPositiveReceipt]
  | cons o h ih =>
    cases o with
    | ownReq t' q => simp [hasPositiveReceipt, ih]
    | rcpt t' q =>
      simp only [hasPositiveReceipt, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, ih,
        List.mem_cons, Obs.rcpt.injEq]
      constructor
      · rintro (⟨rfl, hq⟩ | ⟨q', hq', hm⟩)
        · exact ⟨q, hq, Or.inl ⟨rfl, rfl⟩⟩
        · exact ⟨q', hq', Or.inr hm⟩
      · rintro ⟨q', hq', ⟨rfl, rfl⟩ | hm⟩
        · exact Or.inl ⟨rfl, hq'⟩
        · exact Or.inr ⟨q', hq', hm⟩

/-- E5 request policies, codomain `Fin (κ + 1) = Fin 2`.
B1: period 1 → 1. B2: B in period 2 → 1. B3: A in period 2 → 0 iff a
positive period-1 receipt is in the history. Periods outside `T = {1, 2}` are
never evaluated by a well-formed run; they return 0. -/
def policy : Requester → ℕ → List Obs → Fin 2
  | A, 2, h => if hasPositiveReceipt 1 h then 0 else 1
  | _, 1, _ => 1
  | B, 2, _ => 1
  | _, _, _ => 0

theorem policy_B1 (i : Requester) (h : List Obs) : policy i 1 h = 1 := by
  cases i <;> rfl

theorem policy_B2 (h : List Obs) : policy B 2 h = 1 := rfl

theorem policy_B3 (h : List Obs) :
    (policy A 2 h = 0 ↔ ∃ q, 0 < q ∧ Obs.rcpt 1 q ∈ h) ∧
      (policy A 2 h = 1 ↔ ¬ ∃ q, 0 < q ∧ Obs.rcpt 1 q ∈ h) := by
  rw [← hasPositiveReceipt_iff]
  simp only [policy]
  cases hasPositiveReceipt 1 h <;> decide

/-- The benchmark model: E1 `π = [A, B]`, E3 `n = 2`, `κ = 1`, E5 policies.
E4 (`α = serial π`) is built into `step`. -/
def model : Model Requester where
  π := priority
  n := 2
  κ := 1
  σ := policy

/-- §1.5 `S_LATE`. -/
def S_LATE : List (Event Requester) :=
  [.lock 1, .settle 1, .deliver B 1, .lock 2, .settle 2,
   .deliver A 1, .deliver A 2, .deliver B 2, .collect]

/-- §1.5 `S_EARLY`. -/
def S_EARLY : List (Event Requester) :=
  [.lock 1, .settle 1, .deliver B 1, .deliver A 1, .lock 2,
   .settle 2, .deliver A 2, .deliver B 2, .collect]

theorem wf_S_LATE : WF model S_LATE := by decide
theorem wf_S_EARLY : WF model S_EARLY := by decide

/-- Per-period record row: `(open, req A, req B, grant A, grant B, close)`. -/
def row (c : Config Requester) (t : ℕ) : ℕ × ℕ × ℕ × ℕ × ℕ × ℕ :=
  (c.openS t, c.req t A, c.req t B, c.grant t A, c.grant t B, c.closeS t)

/-- Run record (§3.5): rows for periods 1, 2, the audit log
`(recipient, source, qty, ord, stage)`, and collection for A and B. -/
structure Record where
  rows : List (ℕ × ℕ × ℕ × ℕ × ℕ × ℕ)
  audit : List (AuditReceipt Requester)
  collectedA : ℕ
  collectedB : ℕ
  deriving DecidableEq, Repr

def record (c : Config Requester) : Record :=
  ⟨[row c 1, row c 2], c.audit, c.collected A, c.collected B⟩

/-! ### T16 — the four benchmark traces (§4) -/

/-- Case 1: `ω = 3`, `S_LATE`. -/
theorem case1_record :
    record (run model 3 S_LATE) =
      ⟨[(3, 1, 1, 1, 1, 1), (1, 1, 1, 1, 0, 0)],
       [⟨B, 1, 1, 1, 3⟩, ⟨A, 1, 1, 2, 6⟩, ⟨A, 2, 1, 3, 7⟩, ⟨B, 2, 0, 4, 8⟩],
       2, 1⟩ := by
  decide

/-- Case 2: `ω = 3`, `S_EARLY`. -/
theorem case2_record :
    record (run model 3 S_EARLY) =
      ⟨[(3, 1, 1, 1, 1, 1), (1, 0, 1, 0, 1, 0)],
       [⟨B, 1, 1, 1, 3⟩, ⟨A, 1, 1, 2, 4⟩, ⟨A, 2, 0, 3, 7⟩, ⟨B, 2, 1, 4, 8⟩],
       1, 2⟩ := by
  decide

/-- Case 3a: `ω = 0`, `S_LATE`. -/
theorem case3a_record :
    record (run model 0 S_LATE) =
      ⟨[(0, 1, 1, 0, 0, 0), (0, 1, 1, 0, 0, 0)],
       [⟨B, 1, 0, 1, 3⟩, ⟨A, 1, 0, 2, 6⟩, ⟨A, 2, 0, 3, 7⟩, ⟨B, 2, 0, 4, 8⟩],
       0, 0⟩ := by
  decide

/-- Case 3b: `ω = 0`, `S_EARLY`. -/
theorem case3b_record :
    record (run model 0 S_EARLY) =
      ⟨[(0, 1, 1, 0, 0, 0), (0, 1, 1, 0, 0, 0)],
       [⟨B, 1, 0, 1, 3⟩, ⟨A, 1, 0, 2, 4⟩, ⟨A, 2, 0, 3, 7⟩, ⟨B, 2, 0, 4, 8⟩],
       0, 0⟩ := by
  decide

/-! ### §4 pre-lock histories `h_A(2)` (history immediately before `lock 2`) -/

theorem case1_hA2 : (runL model 3 (S_LATE.take 3)).hist A = [.ownReq 1 1] := by decide
theorem case2_hA2 :
    (runL model 3 (S_EARLY.take 4)).hist A = [.ownReq 1 1, .rcpt 1 1] := by decide
theorem case3a_hA2 : (runL model 0 (S_LATE.take 3)).hist A = [.ownReq 1 1] := by decide
theorem case3b_hA2 :
    (runL model 0 (S_EARLY.take 4)).hist A = [.ownReq 1 1, .rcpt 1 0] := by decide

/-- The prefixes used above end immediately before `lock 2`. -/
theorem lock2_positions :
    S_LATE[3]? = some (.lock 2) ∧ S_EARLY[4]? = some (.lock 2) := by decide

end IndependentArch.Benchmark
