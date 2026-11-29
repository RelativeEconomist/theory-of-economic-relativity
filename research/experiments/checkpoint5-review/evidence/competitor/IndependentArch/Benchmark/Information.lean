/-
Milestone 3 — Benchmark information results (proposal §5.2 T15, §5.3
T17–T21, §6.3 C7–C8). Benchmark data only; the general theorems used here
(T13 `privacy_noninterference`, T14 `requests_measurable`) live in
`IndependentArch.Schedule.Privacy`.
-/
import IndependentArch.Benchmark.Traces
import IndependentArch.Schedule.Privacy

namespace IndependentArch.Benchmark

open IndependentArch.Allocation IndependentArch.Schedule Requester

/-- E2: `Ω = {0, 3}`. -/
def Omega : List ℕ := [0, 3]

/-! ## T15 — hidden stock changes grants despite identical information -/

/-- **T15 `hidden_stock_changes_grants`.** Benchmark-specific. Hypotheses
(realised by `model`): E1 `π = [A, B]`; E2 `Ω = {0, 3}`; E3 `n = 2 ≥ 1`,
`κ = 1`; E4 serial allocation; B1; `S ∈ {S_LATE, S_EARLY}` (both `WF`).
Witness `t = 1`, `ω = 3`, `ω' = 0`. Equal requests are derived from T14. -/
theorem hidden_stock_changes_grants (S : List (Event Requester))
    (hS : S = S_LATE ∨ S = S_EARLY) :
    ∃ ω ∈ Omega, ∃ ω' ∈ Omega, ω ≠ ω' ∧ ∃ t ∈ periods model.n,
      (∀ i, preLockHist model ω S t i = preLockHist model ω' S t i) ∧
      (run model ω S).req t = (run model ω' S).req t ∧
      (run model ω S).grant t ≠ (run model ω' S).grant t := by
  have hWF : WF model S := by rcases hS with rfl | rfl <;> decide
  have hh : ∀ i, preLockHist model 3 S 1 i = preLockHist model 0 S 1 i := by
    intro i; rcases hS with rfl | rfl <;> cases i <;> decide
  refine ⟨3, by decide, 0, by decide, by decide, 1, by decide, hh,
    requests_measurable model hWF.1 hWF.1 3 0 (by decide) hh, ?_⟩
  intro h
  have hA := congrFun h A
  revert hA
  rcases hS with rfl | rfl <;> decide

/-- T15 witness values: pre-lock histories are empty, requests `(1,1)`,
grants `(1,1)` versus `(0,0)`. -/
theorem hidden_stock_witness_values (S : List (Event Requester))
    (hS : S = S_LATE ∨ S = S_EARLY) :
      preLockHist model 3 S 1 A = [] ∧ preLockHist model 3 S 1 B = [] ∧
      preLockHist model 0 S 1 A = [] ∧ preLockHist model 0 S 1 B = [] ∧
      row (run model 3 S) 1 = (3, 1, 1, 1, 1, 1) ∧
      row (run model 0 S) 1 = (0, 1, 1, 0, 0, 0) := by
  rcases hS with rfl | rfl <;> decide

/-- T15 separate remark (not an equal-history witness): under `S_LATE`, with
B2 and B3, period-2 requests are `(1,1)` in both states and grants differ,
while B's pre-lock histories differ. -/
theorem period2_equal_requests_remark :
    preLockHist model 3 S_LATE 2 A = [.ownReq 1 1] ∧
    preLockHist model 0 S_LATE 2 A = [.ownReq 1 1] ∧
    preLockHist model 3 S_LATE 2 B = [.ownReq 1 1, .rcpt 1 1] ∧
    preLockHist model 0 S_LATE 2 B = [.ownReq 1 1, .rcpt 1 0] ∧
    ((run model 3 S_LATE).req 2 A, (run model 3 S_LATE).req 2 B) = (1, 1) ∧
    ((run model 0 S_LATE).req 2 A, (run model 0 S_LATE).req 2 B) = (1, 1) ∧
    ((run model 3 S_LATE).grant 2 A, (run model 3 S_LATE).grant 2 B) = (1, 0) ∧
    ((run model 0 S_LATE).grant 2 A, (run model 0 S_LATE).grant 2 B) = (0, 0) := by
  decide

/-! ## T17 — timing changes requests and grants -/

/-- **T17 `timing_changes_requests_and_grants`.** `ω = 3`. -/
theorem timing_changes_requests_and_grants :
    ((run model 3 S_LATE).req 2 A, (run model 3 S_LATE).req 2 B) = (1, 1) ∧
    ((run model 3 S_EARLY).req 2 A, (run model 3 S_EARLY).req 2 B) = (0, 1) ∧
    ((run model 3 S_LATE).grant 2 A, (run model 3 S_LATE).grant 2 B) = (1, 0) ∧
    ((run model 3 S_EARLY).grant 2 A, (run model 3 S_EARLY).grant 2 B) = (0, 1) := by
  decide

/-! ## T18 — the schedules differ by one event move -/

/-- **T18 `schedules_differ_by_one_move`.** Stage 6 of `S_LATE` (index 5) is
`deliver A 1`; deleting it and reinserting it at stage 4 (index 3) yields
`S_EARLY`. Both schedules are `WF`. -/
theorem schedules_differ_by_one_move :
    S_LATE[5]? = some (.deliver A 1) ∧
    ((S_LATE.eraseIdx 5).insertIdx 3 (.deliver A 1)) = S_EARLY ∧
    WF model S_LATE ∧ WF model S_EARLY := by
  decide

/-! ## T19 — zero receipts do not suppress requests -/

/-- **T19 `zero_receipt_no_suppression`.** `ω = 0`, `S_EARLY`. -/
theorem zero_receipt_no_suppression :
    preLockHist model 0 S_EARLY 2 A = [.ownReq 1 1, .rcpt 1 0] ∧
    (run model 0 S_EARLY).req 2 A = 1 := by
  decide

/-! ## T20 — counterfactual settlement replay -/

/-- The configuration of `run 3 S_LATE` after its first four events. -/
def lateBeforeSettle2 : Config Requester := runL model 3 (S_LATE.take 4)

/-- Replace only A's period-2 request with 0. -/
def lateReplay : Config Requester :=
  { lateBeforeSettle2 with
    req := upd lateBeforeSettle2.req 2 (upd (lateBeforeSettle2.req 2) A 0) }

/-- **T20 `late_counterfactual_replay`.** -/
theorem late_counterfactual_replay :
    S_LATE[4]? = some (.settle 2) ∧
    lateBeforeSettle2.stock = 1 ∧
    (lateBeforeSettle2.req 2 A, lateBeforeSettle2.req 2 B) = (1, 1) ∧
    (lateReplay.req 2 A, lateReplay.req 2 B) = (0, 1) ∧
    ((step model lateReplay (.settle 2)).grant 2 A,
      (step model lateReplay (.settle 2)).grant 2 B) = (0, 1) := by
  decide

/-! ## T21 — ordinal projections cannot identify timing -/

/-- `πQ`: `(recipient, source, qty, ord)`. -/
def projQ (a : AuditReceipt Requester) : Requester × ℕ × ℕ × ℕ :=
  (a.recipient, a.source, a.qty, a.ord)

/-- `πO`: `(recipient, source, ord)`. -/
def projO (a : AuditReceipt Requester) : Requester × ℕ × ℕ :=
  (a.recipient, a.source, a.ord)

/-- **T21 (a)** stock zero: quantities, ordinals, requests and grants all
agree; only the stage of `(A, 1)` and A's pre-lock history differ. -/
theorem ordinal_projection_insufficient_zero :
    (run model 0 S_LATE).audit.map projQ =
      [(B, 1, 0, 1), (A, 1, 0, 2), (A, 2, 0, 3), (B, 2, 0, 4)] ∧
    (run model 0 S_EARLY).audit.map projQ =
      [(B, 1, 0, 1), (A, 1, 0, 2), (A, 2, 0, 3), (B, 2, 0, 4)] ∧
    (record (run model 0 S_LATE)).rows = (record (run model 0 S_EARLY)).rows ∧
    (run model 0 S_LATE).audit.map AuditReceipt.stage = [3, 6, 7, 8] ∧
    (run model 0 S_EARLY).audit.map AuditReceipt.stage = [3, 4, 7, 8] ∧
    preLockHist model 0 S_LATE 2 A = [.ownReq 1 1] ∧
    preLockHist model 0 S_EARLY 2 A = [.ownReq 1 1, .rcpt 1 0] := by
  decide

/-- **T21 (b)** stock three: `πO` agrees, `πQ` differs in period-2
quantities, and period-2 requests differ. -/
theorem ordinal_projection_insufficient_three :
    (run model 3 S_LATE).audit.map projO = [(B, 1, 1), (A, 1, 2), (A, 2, 3), (B, 2, 4)] ∧
    (run model 3 S_EARLY).audit.map projO = [(B, 1, 1), (A, 1, 2), (A, 2, 3), (B, 2, 4)] ∧
    (run model 3 S_LATE).audit.map projQ ≠ (run model 3 S_EARLY).audit.map projQ ∧
    ((run model 3 S_LATE).req 2 A, (run model 3 S_LATE).req 2 B) ≠
      ((run model 3 S_EARLY).req 2 A, (run model 3 S_EARLY).req 2 B) := by
  decide

/-! ## C7 — global ordinals in private observations would break privacy -/

/-- C7 uses a one-period instance (`n = 1`) of the same population, priority,
cap and policies. -/
def model1 : Model Requester := { model with n := 1 }

def S7 : List (Event Requester) := [.lock 1, .settle 1, .deliver A 1, .deliver B 1, .collect]
def S7' : List (Event Requester) := [.lock 1, .settle 1, .deliver B 1, .deliver A 1, .collect]

/-- The revision-1 observation of a requester: its receipts together with the
*global* delivery ordinal (`rcpt t q k`), read from the audit log. -/
def rev1Receipts (i : Requester) (c : Config Requester) : List (ℕ × ℕ × ℕ) :=
  (c.audit.filter (fun a => decide (a.recipient = i))).map fun a => (a.source, a.qty, a.ord)

/-- **C7.** B's projection and own grants coincide, so by T13 B's actual
histories coincide. But a revision-1 observation carrying global ordinals
would differ (ordinal 2 versus 1). -/
theorem C7_global_ordinals_break_privacy :
    WF model1 S7 ∧ WF model1 S7' ∧
    proj B S7 = proj B S7' ∧
    (run model1 3 S7).grant 1 B = (run model1 3 S7').grant 1 B ∧
    (run model1 3 S7).hist B = (run model1 3 S7').hist B ∧
    rev1Receipts B (run model1 3 S7) = [(1, 1, 2)] ∧
    rev1Receipts B (run model1 3 S7') = [(1, 1, 1)] := by
  decide

/-- C7, the equal-history clause obtained from T13 rather than by evaluation. -/
theorem C7_hist_by_T13 : (run model1 3 S7).hist B = (run model1 3 S7').hist B := by
  have hWF : WF model1 S7 := by decide
  have hWF' : WF model1 S7' := by decide
  exact privacy_noninterference model1 hWF.1 hWF'.1 3 3 S7 [] S7' [] (by simp) (by simp) B
    (by decide) (by
      intro t ht
      have hp : proj B S7 = [.lock 1, .deliver B 1] := by decide
      rw [hp] at ht
      have h1 : t = 1 := by simpa using ht
      subst h1
      decide)

/-! ## C8 — unconditional noninterference is false -/

/-- **C8.** Cases 1 and 2: B's private projections are identical, but B's
period-2 grant differs (0 versus 1), so T13's own-grant proviso fails and B's
histories differ. -/
theorem C8_unconditional_noninterference_false :
    proj B S_LATE = [.lock 1, .deliver B 1, .lock 2, .deliver B 2] ∧
    proj B S_EARLY = [.lock 1, .deliver B 1, .lock 2, .deliver B 2] ∧
    (run model 3 S_LATE).grant 2 B = 0 ∧ (run model 3 S_EARLY).grant 2 B = 1 ∧
    (run model 3 S_LATE).hist B ≠ (run model 3 S_EARLY).hist B := by
  decide

end IndependentArch.Benchmark
