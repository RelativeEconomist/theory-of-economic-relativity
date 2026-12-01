/-
Milestone 2 — Events, schedules, configurations, transitions (definitions).

Source: independent-architecture-proposal.md, Revision 4
(SHA-256 1cfed746e453e83dfa8575274c9e383af6c7efbcc524d1024ed4af9bd88a45f9),
§1.4–§1.7, §2.1, §2.3, §3.1–§3.5.

General: no benchmark data. Periods are natural numbers; `T = periods n =
[1, …, n]`.
-/
import IndependentArch.Allocation.Theorems

namespace IndependentArch.Schedule

open IndependentArch.Allocation

universe u

/-- The period set `T = {1, …, n}` as a list (proposal §1.2). -/
def periods (n : ℕ) : List ℕ := List.range' 1 n

/-- Private observations (§1.4). They carry no global index. -/
inductive Obs
  | ownReq (t q : ℕ)
  | rcpt (t q : ℕ)
  deriving DecidableEq, Repr

/-- Events (§1.5). -/
inductive Event (I : Type u)
  | lock (t : ℕ)
  | settle (t : ℕ)
  | deliver (i : I) (t : ℕ)
  | collect
  deriving DecidableEq, Repr

/-- Audit receipts (§1.4): recipient, source period, quantity, global
1-based delivery ordinal, 1-based schedule stage. -/
structure AuditReceipt (I : Type u) where
  recipient : I
  source : ℕ
  qty : ℕ
  ord : ℕ
  stage : ℕ
  deriving DecidableEq, Repr

/-- Model parameters: priority list `π`, horizon `n`, request cap `κ`, and
request policies `σ i t : H_i → {0,…,κ}` (§0 P5, §2.1 A8). The policy is a
total function of the period; the run only evaluates it at `lock t`. -/
structure Model (I : Type u) where
  π : List I
  n : ℕ
  κ : ℕ
  σ : I → ℕ → List Obs → Fin (κ + 1)

/-- Configurations (§1.6). Per-period fields are functions of the period. -/
structure Config (I : Type u) where
  stock : ℕ
  req : ℕ → I → ℕ
  grant : ℕ → I → ℕ
  openS : ℕ → ℕ
  closeS : ℕ → ℕ
  hist : I → List Obs
  audit : List (AuditReceipt I)
  stage : ℕ
  collected : I → ℕ

/-- Non-dependent point update (equivalent to `Function.update`). -/
def upd {α β : Type*} [DecidableEq α] (f : α → β) (a : α) (b : β) : α → β :=
  fun x => if x = a then b else f x

variable {I : Type u} [DecidableEq I]

/-- Initial configuration for opening stock `ω` (§3.4). -/
def init (ω : ℕ) : Config I where
  stock := ω
  req := fun _ _ => 0
  grant := fun _ _ => 0
  openS := fun _ => 0
  closeS := fun _ => 0
  hist := fun _ => []
  audit := []
  stage := 0
  collected := fun _ => 0

/-- The transition rule (§3.4). Every event increments `stage`. -/
def step (M : Model I) (c : Config I) : Event I → Config I
  | .lock t =>
    { c with
      req := upd c.req t (fun i => (M.σ i t (c.hist i) : ℕ))
      hist := fun i => c.hist i ++ [Obs.ownReq t (M.σ i t (c.hist i) : ℕ)]
      stage := c.stage + 1 }
  | .settle t =>
    { c with
      grant := upd c.grant t (serial M.π c.stock (c.req t))
      openS := upd c.openS t c.stock
      stock := c.stock - listSum M.π (serial M.π c.stock (c.req t))
      closeS := upd c.closeS t (c.stock - listSum M.π (serial M.π c.stock (c.req t)))
      stage := c.stage + 1 }
  | .deliver i t =>
    { c with
      hist := upd c.hist i (c.hist i ++ [Obs.rcpt t (c.grant t i)])
      audit := c.audit ++ [⟨i, t, c.grant t i, c.audit.length + 1, c.stage + 1⟩]
      stage := c.stage + 1 }
  | .collect =>
    { c with
      collected := fun i => ((periods M.n).map fun t => c.grant t i).sum
      stage := c.stage + 1 }

/-- Run a list of events from `init ω`. For a prefix `P` of a schedule this is
the configuration after `P`. -/
def runL (M : Model I) (ω : ℕ) (P : List (Event I)) : Config I :=
  P.foldl (step M) (init ω)

/-- Complete run (§3.4). -/
def run (M : Model I) (ω : ℕ) (S : List (Event I)) : Config I := runL M ω S

/-! ### Well-formedness (§1.5)

"`a` comes before `b`" is encoded as `[a, b].Sublist S`. For events that occur
at most once, which (F-b) and (F-f) guarantee here, this is exactly
index order. -/

/-- (F-a) helper: an event mentions only periods in `T`. -/
def Event.periodIn (n : ℕ) : Event I → Prop
  | .lock t => t ∈ periods n
  | .settle t => t ∈ periods n
  | .deliver _ t => t ∈ periods n
  | .collect => True

instance Event.decPeriodIn (n : ℕ) : (e : Event I) → Decidable (e.periodIn n)
  | .lock t => inferInstanceAs (Decidable (t ∈ periods n))
  | .settle t => inferInstanceAs (Decidable (t ∈ periods n))
  | .deliver _ t => inferInstanceAs (Decidable (t ∈ periods n))
  | .collect => inferInstanceAs (Decidable True)

/-- (F-e) helper: a delivery comes after the settlement it reports. -/
def Event.causalIn (S : List (Event I)) : Event I → Prop
  | .deliver i t => List.Sublist [.settle t, .deliver i t] S
  | _ => True

instance Event.decCausalIn (S : List (Event I)) : (e : Event I) → Decidable (e.causalIn S)
  | .lock _ => inferInstanceAs (Decidable True)
  | .settle _ => inferInstanceAs (Decidable True)
  | .deliver i t => inferInstanceAs (Decidable (List.Sublist [.settle t, .deliver i t] S))
  | .collect => inferInstanceAs (Decidable True)

/-- (F-f) helper: a delivery occurs at most once. -/
def Event.onceIfDeliver (S : List (Event I)) : Event I → Prop
  | .deliver i t => S.count (.deliver i t) ≤ 1
  | _ => True

instance Event.decOnceIfDeliver (S : List (Event I)) :
    (e : Event I) → Decidable (e.onceIfDeliver S)
  | .lock _ => inferInstanceAs (Decidable True)
  | .settle _ => inferInstanceAs (Decidable True)
  | .deliver i t => inferInstanceAs (Decidable (S.count (.deliver i t) ≤ 1))
  | .collect => inferInstanceAs (Decidable True)

/-- `WF_F` — the fundamental well-formedness conditions (F-a)–(F-f). -/
structure WF_F (n : ℕ) (S : List (Event I)) : Prop where
  /-- (F-a) every period mentioned by an event lies in `T`. -/
  periodIn : ∀ e ∈ S, e.periodIn n
  /-- (F-b) `lock t` and `settle t` each occur exactly once, for `t ∈ T`. -/
  once : ∀ t ∈ periods n, S.count (.lock t) = 1 ∧ S.count (.settle t) = 1
  /-- (F-c) `lock t` comes before `settle t`. -/
  lockBeforeSettle : ∀ t ∈ periods n, List.Sublist [.lock t, .settle t] S
  /-- (F-d) for `t < n`, `settle t` comes before `lock (t+1)`. -/
  settleBeforeNextLock :
    ∀ t ∈ periods n, t < n → List.Sublist [.settle t, .lock (t + 1)] S
  /-- (F-e) receipt causality. -/
  causal : ∀ e ∈ S, e.causalIn S
  /-- (F-f) each delivery occurs at most once. -/
  deliverAtMostOnce : ∀ e ∈ S, e.onceIfDeliver S

/-- `WF_C` — the scheduling conventions (C-a), (C-b). -/
structure WF_C (π : List I) (n : ℕ) (S : List (Event I)) : Prop where
  /-- (C-a, convention U1) every `(i, t) ∈ π × T` has a delivery. -/
  deliverAll : ∀ i ∈ π, ∀ t ∈ periods n, Event.deliver i t ∈ S
  /-- (C-b, convention U5) `collect` occurs exactly once … -/
  collectOnce : S.count .collect = 1
  /-- … and is last. -/
  collectLast : S.getLast? = some .collect

/-- `WF S := WF_F S ∧ WF_C S` (§1.5). -/
def WF (M : Model I) (S : List (Event I)) : Prop := WF_F M.n S ∧ WF_C M.π M.n S

theorem WF_F_iff (n : ℕ) (S : List (Event I)) :
    WF_F n S ↔
      (∀ e ∈ S, e.periodIn n) ∧
      (∀ t ∈ periods n, S.count (.lock t) = 1 ∧ S.count (.settle t) = 1) ∧
      (∀ t ∈ periods n, List.Sublist [.lock t, .settle t] S) ∧
      (∀ t ∈ periods n, t < n → List.Sublist [.settle t, .lock (t + 1)] S) ∧
      (∀ e ∈ S, e.causalIn S) ∧
      (∀ e ∈ S, e.onceIfDeliver S) :=
  ⟨fun h => ⟨h.periodIn, h.once, h.lockBeforeSettle, h.settleBeforeNextLock, h.causal,
      h.deliverAtMostOnce⟩,
    fun ⟨a, b, c, d, e, f⟩ => ⟨a, b, c, d, e, f⟩⟩

theorem WF_C_iff (π : List I) (n : ℕ) (S : List (Event I)) :
    WF_C π n S ↔
      (∀ i ∈ π, ∀ t ∈ periods n, Event.deliver i t ∈ S) ∧
      S.count .collect = 1 ∧ S.getLast? = some .collect :=
  ⟨fun h => ⟨h.deliverAll, h.collectOnce, h.collectLast⟩, fun ⟨a, b, c⟩ => ⟨a, b, c⟩⟩

instance (n : ℕ) (S : List (Event I)) : Decidable (WF_F n S) :=
  decidable_of_iff _ (WF_F_iff n S).symm

instance (π : List I) (n : ℕ) (S : List (Event I)) : Decidable (WF_C π n S) :=
  decidable_of_iff _ (WF_C_iff π n S).symm

instance (M : Model I) (S : List (Event I)) : Decidable (WF M S) :=
  inferInstanceAs (Decidable (_ ∧ _))

end IndependentArch.Schedule
