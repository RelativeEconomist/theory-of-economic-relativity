/-
Milestone 3 — Privacy and measurability (proposal §1.7, §2.1 A7–A8, §5.2
T13–T14). General; no benchmark data.
-/
import IndependentArch.Schedule.Theorems

namespace IndependentArch.Schedule

open IndependentArch.Allocation IndependentArch.Schedule.ListLemmas

universe u

variable {I : Type u} [DecidableEq I]

/-! ## Private projection and replay -/

/-- Events requester `i` observes (§1.7): every `lock t`, and `deliver i t`. -/
def Event.observedBy (i : I) : Event I → Bool
  | .lock _ => true
  | .deliver j _ => decide (j = i)
  | _ => false

/-- `proj_i(P)` (§1.7). -/
def proj (i : I) (P : List (Event I)) : List (Event I) := P.filter (Event.observedBy i)

/-- What `i`'s history becomes after one event, given `i`'s own grant
function `g`. It uses only `i`'s own policy, `i`'s own grants, and `i`'s
current history. -/
def obsStep (M : Model I) (i : I) (g : ℕ → ℕ) (h : List Obs) : Event I → List Obs
  | .lock t => h ++ [Obs.ownReq t (M.σ i t h : ℕ)]
  | .deliver j t => if j = i then h ++ [Obs.rcpt t (g t)] else h
  | _ => h

variable (M : Model I)

/-- Replaying only the observed events gives the same history. -/
theorem foldl_obsStep_proj (i : I) (g : ℕ → ℕ) :
    ∀ (L : List (Event I)) (h : List Obs),
      L.foldl (obsStep M i g) h = (proj i L).foldl (obsStep M i g) h := by
  intro L
  induction L with
  | nil => intro h; rfl
  | cons e L ih =>
    intro h
    cases e with
    | lock t => simp [proj, Event.observedBy, ih, List.filter_cons]
    | settle t => simp [proj, Event.observedBy, ih, obsStep]
    | deliver j t =>
      by_cases hj : j = i
      · subst hj; simp [proj, Event.observedBy, ih]
      · simp [proj, Event.observedBy, ih, obsStep, hj]
    | collect => simp [proj, Event.observedBy, ih, obsStep]

/-- The replay depends on `g` only at periods `t` with `deliver i t` in the list. -/
theorem foldl_obsStep_congr (i : I) (g g' : ℕ → ℕ) :
    ∀ (L : List (Event I)) (h : List Obs),
      (∀ t, Event.deliver i t ∈ L → g t = g' t) →
        L.foldl (obsStep M i g) h = L.foldl (obsStep M i g') h := by
  intro L
  induction L with
  | nil => intro h _; rfl
  | cons e L ih =>
    intro h hg
    have hg' : ∀ t, Event.deliver i t ∈ L → g t = g' t :=
      fun t ht => hg t (List.mem_cons_of_mem _ ht)
    simp only [List.foldl_cons]
    have hstep : obsStep M i g h e = obsStep M i g' h e := by
      cases e with
      | deliver j t =>
        by_cases hj : j = i
        · subst hj
          simp [obsStep, hg t (by simp)]
        · simp [obsStep, hj]
      | lock _ => rfl
      | settle _ => rfl
      | collect => rfl
    rw [hstep]
    exact ih _ hg'

/-- In a well-formed schedule, `i`'s history after any prefix `P` is the
replay of `P` with `i`'s final grants. -/
theorem hist_eq_replay {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ) (i : I) :
    ∀ P R, S = P ++ R →
      (runL M ω P).hist i = P.foldl (obsStep M i (fun t => (run M ω S).grant t i)) [] := by
  refine prefix_induction M ω S
    (fun P c => c.hist i = P.foldl (obsStep M i (fun t => (run M ω S).grant t i)) [])
    rfl ?_
  intro P e R hS ih
  rw [List.foldl_concat, ← ih]
  cases e with
  | lock t => rfl
  | settle t => rfl
  | collect => rfl
  | deliver j t =>
    change upd (runL M ω P).hist j _ i = _
    simp only [upd, obsStep]
    by_cases hij : i = j
    · subst hij
      simp only [ite_true]
      -- the grant reported at delivery is the final grant
      have heS : Event.deliver i t ∈ S := by simp [hS]
      have hcausal := hWF.causal _ heS
      have hcd := hWF.count_deliver heS
      rw [hS] at hcausal hcd
      have hset : Event.settle t ∈ P :=
        mem_left_of_before (by simp) (not_mem_of_count_middle hcd).2 hcausal
      have hcs := hWF.count_settle (t := t) (by rw [hS]; exact List.mem_append_left _ hset)
      rw [hS] at hcs
      have hR : Event.settle t ∉ Event.deliver i t :: R :=
        not_mem_right_of_mem_left hcs.le hset
      have hfin : (run M ω S).grant t i = (runL M ω P).grant t i := by
        rw [hS, run, runL_append,
          foldl_grant_frame M t (Event.deliver i t :: R) _ (forall_ne_of_not_mem hR)]
      rw [hfin]
    · have hji : ¬ j = i := fun h => hij h.symm
      simp only [hij, hji, ite_false]

/-- **T13 `privacy_noninterference`.** Hypotheses: one model `M`; `WF_F M.n S`
and `WF_F M.n S'`; prefixes `S = P ++ R`, `S' = P' ++ R'`; equal private
projections `proj_i P = proj_i P'`; and equal own grants
`grant^{ω,S}_t i = grant^{ω',S'}_t i` for every `deliver i t ∈ proj_i P`.
Conclusion: `i`'s histories after `P` and `P'` coincide. -/
theorem privacy_noninterference {S S' : List (Event I)} (hWF : WF_F M.n S)
    (hWF' : WF_F M.n S') (ω ω' : ℕ) (P R P' R' : List (Event I))
    (hS : S = P ++ R) (hS' : S' = P' ++ R') (i : I)
    (hproj : proj i P = proj i P')
    (hgrant : ∀ t, Event.deliver i t ∈ proj i P →
      (run M ω S).grant t i = (run M ω' S').grant t i) :
    (runL M ω P).hist i = (runL M ω' P').hist i := by
  rw [hist_eq_replay M hWF ω i P R hS, hist_eq_replay M hWF' ω' i P' R' hS',
    foldl_obsStep_proj M i _ P, foldl_obsStep_proj M i _ P', ← hproj]
  exact foldl_obsStep_congr M i _ _ (proj i P) [] hgrant

/-! ## T14 — measurability of requests -/

/-- `h_i^{ω,S}(t)`: `i`'s history immediately before `lock t` (§1.7). -/
def preLockHist (ω : ℕ) (S : List (Event I)) (t : ℕ) (i : I) : List Obs :=
  (runL M ω (S.takeWhile (fun e => e != Event.lock t))).hist i

omit [DecidableEq I] in
theorem takeWhile_ne_split [DecidableEq I] {a : Event I} {l₁ l₂ : List (Event I)}
    (h : a ∉ l₁) : (l₁ ++ a :: l₂).takeWhile (fun e => e != a) = l₁ := by
  induction l₁ with
  | nil => simp
  | cons x l₁ ih =>
    have hx : x ≠ a := fun hx => h (by simp [hx])
    have hl : a ∉ l₁ := fun hl => h (by simp [hl])
    simp [hx, ih hl]

/-- The locked period-`t` request is the policy applied to the pre-lock
history. Hypotheses: `WF_F M.n S`, `t ∈ T`. -/
theorem run_req_eq_policy {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ) {t : ℕ}
    (ht : t ∈ periods M.n) (i : I) :
    (run M ω S).req t i = (M.σ i t (preLockHist M ω S t i) : ℕ) := by
  obtain ⟨l₁, l₂, hS, hn₁, hn₂⟩ := split_of_count_eq_one (hWF.once t ht).1
  unfold preLockHist
  rw [hS, takeWhile_ne_split hn₁, run, runL_append, List.foldl_cons,
    foldl_req_frame M t l₂ _ (forall_ne_of_not_mem hn₂)]
  simp [step, upd]

/-- **T14 `requests_measurable`.** Hypotheses: one model `M` (same policies);
`WF_F M.n S`, `WF_F M.n S'`; `t ∈ T`; equal pre-lock histories for every
requester. Conclusion: equal locked period-`t` request profiles. -/
theorem requests_measurable {S S' : List (Event I)} (hWF : WF_F M.n S)
    (hWF' : WF_F M.n S') (ω ω' : ℕ) {t : ℕ} (ht : t ∈ periods M.n)
    (hh : ∀ i, preLockHist M ω S t i = preLockHist M ω' S' t i) :
    (run M ω S).req t = (run M ω' S').req t := by
  funext i
  rw [run_req_eq_policy M hWF ω ht, run_req_eq_policy M hWF' ω' ht, hh i]

end IndependentArch.Schedule
