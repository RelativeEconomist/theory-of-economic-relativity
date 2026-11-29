/-
Milestone 2 — Dynamic / run theorems T8–T12 (proposal §5.2).

Every hypothesis is an explicit argument. No benchmark data.
Allocation facts are reused from Milestone 1 (`serial_conservation`,
`serial_feasible`, `serial_le_req`, `serial_sum_eq_min`).
-/
import IndependentArch.Schedule.Basic
import IndependentArch.Schedule.Lists

namespace IndependentArch.Schedule

open IndependentArch.Allocation IndependentArch.Schedule.ListLemmas

universe u

variable {I : Type u} [DecidableEq I]

/-! ## Periods -/

theorem mem_periods {n t : ℕ} : t ∈ periods n ↔ 1 ≤ t ∧ t ≤ n := by
  simp only [periods, List.mem_range'_1]
  omega

theorem periods_succ (k : ℕ) : periods (k + 1) = periods k ++ [k + 1] := by
  simp only [periods, List.range'_concat, Nat.one_mul, Nat.add_comm]

theorem length_periods (n : ℕ) : (periods n).length = n := by
  simp [periods]

theorem nodup_periods (n : ℕ) : (periods n).Nodup := List.nodup_range' 1 (by omega)

/-! ## Run mechanics -/

section Mechanics

variable (M : Model I)

theorem runL_concat (ω : ℕ) (P : List (Event I)) (e : Event I) :
    runL M ω (P ++ [e]) = step M (runL M ω P) e :=
  List.foldl_concat _ _ _ _

theorem runL_append (ω : ℕ) (P Q : List (Event I)) :
    runL M ω (P ++ Q) = Q.foldl (step M) (runL M ω P) :=
  List.foldl_append

/-- A field `f` that no event of `l` touches is unchanged by running `l`. -/
theorem foldl_frame {β : Type*} (f : Config I → β) (touch : Event I → Prop)
    (hstep : ∀ c e, ¬ touch e → f (step M c e) = f c) :
    ∀ (l : List (Event I)) (c : Config I), (∀ e ∈ l, ¬ touch e) →
      f (l.foldl (step M) c) = f c := by
  intro l
  induction l with
  | nil => intro c _; rfl
  | cons e l ih =>
    intro c h
    rw [List.foldl_cons, ih _ (fun e' he' => h e' (by simp [he'])),
      hstep c e (h e (by simp))]

/-- An invariant preserved by every step holds after running any list. -/
theorem foldl_inv (Inv : Config I → Prop) (h : ∀ c e, Inv c → Inv (step M c e)) :
    ∀ (l : List (Event I)) (c : Config I), Inv c → Inv (l.foldl (step M) c) := by
  intro l
  induction l with
  | nil => intro c hc; exact hc
  | cons e l ih => intro c hc; exact ih _ (h c e hc)

/-- Induction over the prefixes of a fixed schedule `S`. -/
theorem prefix_induction (ω : ℕ) (S : List (Event I))
    (Inv : List (Event I) → Config I → Prop)
    (h0 : Inv [] (init ω))
    (hstep : ∀ P e R, S = P ++ e :: R → Inv P (runL M ω P) →
      Inv (P ++ [e]) (step M (runL M ω P) e)) :
    ∀ P R, S = P ++ R → Inv P (runL M ω P) := by
  intro P
  induction P using List.reverseRecOn with
  | nil => intro _ _; exact h0
  | append_singleton P e ih =>
    intro R hS
    rw [runL_concat]
    exact hstep P e R (by simp [hS]) (ih (e :: R) (by simp [hS]))

/-! ### Single-step field lemmas -/

/-- `e` is a settlement event. -/
def _root_.IndependentArch.Schedule.Event.isSettle : Event I → Prop
  | .settle _ => True
  | _ => False

theorem step_stock_of_not_settle (c : Config I) {e : Event I} (h : ¬ e.isSettle) :
    (step M c e).stock = c.stock := by
  cases e <;> simp_all [step, Event.isSettle]

theorem step_stock_settle (c : Config I) (t : ℕ) :
    (step M c (.settle t)).stock = c.stock - listSum M.π (serial M.π c.stock (c.req t)) :=
  rfl

theorem step_grant_settle_self (c : Config I) (t : ℕ) :
    (step M c (.settle t)).grant t = serial M.π c.stock (c.req t) := by
  simp [step, upd]

theorem step_openS_settle_self (c : Config I) (t : ℕ) :
    (step M c (.settle t)).openS t = c.stock := by
  simp [step, upd]

theorem step_closeS_settle_self (c : Config I) (t : ℕ) :
    (step M c (.settle t)).closeS t =
      c.stock - listSum M.π (serial M.π c.stock (c.req t)) := by
  simp [step, upd]

theorem step_grant_of_ne (c : Config I) {e : Event I} {t : ℕ} (h : e ≠ .settle t) :
    (step M c e).grant t = c.grant t := by
  cases e with
  | settle t' =>
    have : t ≠ t' := fun h' => h (by rw [h'])
    simp [step, upd, this]
  | lock _ => rfl
  | deliver _ _ => rfl
  | collect => rfl

theorem step_openS_of_ne (c : Config I) {e : Event I} {t : ℕ} (h : e ≠ .settle t) :
    (step M c e).openS t = c.openS t := by
  cases e with
  | settle t' =>
    have : t ≠ t' := fun h' => h (by rw [h'])
    simp [step, upd, this]
  | lock _ => rfl
  | deliver _ _ => rfl
  | collect => rfl

theorem step_closeS_of_ne (c : Config I) {e : Event I} {t : ℕ} (h : e ≠ .settle t) :
    (step M c e).closeS t = c.closeS t := by
  cases e with
  | settle t' =>
    have : t ≠ t' := fun h' => h (by rw [h'])
    simp [step, upd, this]
  | lock _ => rfl
  | deliver _ _ => rfl
  | collect => rfl

theorem step_req_of_ne (c : Config I) {e : Event I} {t : ℕ} (h : e ≠ .lock t) :
    (step M c e).req t = c.req t := by
  cases e with
  | lock t' =>
    have : t ≠ t' := fun h' => h (by rw [h'])
    simp [step, upd, this]
  | settle _ => rfl
  | deliver _ _ => rfl
  | collect => rfl

theorem foldl_stock_frame (l : List (Event I)) (c : Config I)
    (h : ∀ e ∈ l, ¬ e.isSettle) : (l.foldl (step M) c).stock = c.stock :=
  foldl_frame M (fun c => c.stock) _ (fun c _ he => step_stock_of_not_settle M c he) l c h

theorem foldl_grant_frame (t : ℕ) (l : List (Event I)) (c : Config I)
    (h : ∀ e ∈ l, e ≠ .settle t) : (l.foldl (step M) c).grant t = c.grant t :=
  foldl_frame M (fun c => c.grant t) (fun e => e = .settle t)
    (fun c _ he => step_grant_of_ne M c he) l c h

theorem foldl_openS_frame (t : ℕ) (l : List (Event I)) (c : Config I)
    (h : ∀ e ∈ l, e ≠ .settle t) : (l.foldl (step M) c).openS t = c.openS t :=
  foldl_frame M (fun c => c.openS t) (fun e => e = .settle t)
    (fun c _ he => step_openS_of_ne M c he) l c h

theorem foldl_closeS_frame (t : ℕ) (l : List (Event I)) (c : Config I)
    (h : ∀ e ∈ l, e ≠ .settle t) : (l.foldl (step M) c).closeS t = c.closeS t :=
  foldl_frame M (fun c => c.closeS t) (fun e => e = .settle t)
    (fun c _ he => step_closeS_of_ne M c he) l c h

theorem foldl_req_frame (t : ℕ) (l : List (Event I)) (c : Config I)
    (h : ∀ e ∈ l, e ≠ .lock t) : (l.foldl (step M) c).req t = c.req t :=
  foldl_frame M (fun c => c.req t) (fun e => e = .lock t)
    (fun c _ he => step_req_of_ne M c he) l c h

end Mechanics

/-- `a ∉ l` as "no element of `l` equals `a`". -/
theorem forall_ne_of_not_mem {α : Type*} {a : α} {l : List α} (h : a ∉ l) :
    ∀ e ∈ l, e ≠ a :=
  fun _ he hea => h (hea ▸ he)

/-! ## Consequences of well-formedness -/

section WFFacts

variable {n : ℕ} {S : List (Event I)} (hWF : WF_F n S)
include hWF

theorem WF_F.period_of_settle_mem {t : ℕ} (h : Event.settle t ∈ S) : t ∈ periods n :=
  hWF.periodIn _ h

theorem WF_F.count_settle {t : ℕ} (h : Event.settle t ∈ S) : S.count (.settle t) = 1 :=
  (hWF.once t (hWF.period_of_settle_mem h)).2

theorem WF_F.count_lock {t : ℕ} (h : Event.lock t ∈ S) : S.count (.lock t) = 1 :=
  (hWF.once t (hWF.periodIn _ h)).1

theorem WF_F.count_deliver {i : I} {t : ℕ} (h : Event.deliver i t ∈ S) :
    S.count (.deliver i t) ≤ 1 :=
  hWF.deliverAtMostOnce _ h

/-- `settle t` comes before `settle (t+1)`. -/
theorem WF_F.settle_before_succ {t : ℕ} (ht : t ∈ periods n) (htn : t < n) :
    List.Sublist [.settle t, .settle (t + 1)] S := by
  have ht1 : t + 1 ∈ periods n := by rw [mem_periods] at ht ⊢; omega
  exact before_trans (b := .lock (t + 1)) (by simp) (hWF.once (t + 1) ht1).1
    (hWF.settleBeforeNextLock t ht htn) (hWF.lockBeforeSettle (t + 1) ht1)

/-- Settlements occur in period order. -/
theorem WF_F.settle_before {t u : ℕ} (ht : t ∈ periods n) (hu : u ∈ periods n)
    (htu : t < u) : List.Sublist [.settle t, .settle u] S := by
  obtain ⟨k, rfl⟩ : ∃ k, u = t + 1 + k := ⟨u - t - 1, by omega⟩
  induction k with
  | zero =>
    exact hWF.settle_before_succ ht (by rw [mem_periods] at hu; omega)
  | succ k ih =>
    have hk : t + 1 + k ∈ periods n := by rw [mem_periods] at ht hu ⊢; omega
    have h₁ := ih hk (by omega)
    have h₂ := hWF.settle_before_succ hk (by rw [mem_periods] at hu; omega)
    have hne : (Event.settle t : Event I) ≠ .settle (t + 1 + k) := by simp; omega
    have := before_trans hne (hWF.once _ hk).2 h₁ h₂
    have e : t + 1 + (k + 1) = t + 1 + k + 1 := by omega
    rw [e]
    exact this

/-- `S` has no repeated events (every event occurs at most once). -/
theorem WF_F.nodup (hcol : S.count .collect = 1) : S.Nodup := by
  rw [List.nodup_iff_count_le_one]
  intro a
  by_cases ha : a ∈ S
  · cases a with
    | lock t => exact (hWF.count_lock ha).le
    | settle t => exact (hWF.count_settle ha).le
    | deliver i t => exact hWF.count_deliver ha
    | collect => exact hcol.le
  · rw [List.count_eq_zero.mpr ha]
    exact Nat.zero_le 1

end WFFacts

/-! ## T8 — conservation -/

section T8

variable (M : Model I)

omit [DecidableEq I] in
theorem listSum_zero (π : List I) : listSum π (fun _ => 0) = 0 :=
  listSum_eq_zero (fun _ _ => rfl)

/-- T8 first clause holds for every configuration reachable from `init`. -/
theorem consInv_step (hπ : M.π.Nodup) (c : Config I) (e : Event I)
    (h : ∀ t, c.openS t = listSum M.π (c.grant t) + c.closeS t) :
    ∀ t, (step M c e).openS t = listSum M.π ((step M c e).grant t) + (step M c e).closeS t := by
  intro t
  by_cases he : e = .settle t
  · subst he
    rw [step_openS_settle_self, step_grant_settle_self, step_closeS_settle_self]
    have := serial_feasible M.π hπ c.stock (c.req t)
    unfold StockFeasible at this
    omega
  · rw [step_openS_of_ne M c he, step_grant_of_ne M c he, step_closeS_of_ne M c he]
    exact h t

/-- **T8 (clause 1) `run_open_eq`.** Hypothesis: `M.π.Nodup`. Holds for every
`t` and every schedule; well-formedness is not needed. -/
theorem run_open_eq (hπ : M.π.Nodup) (ω : ℕ) (S : List (Event I)) (t : ℕ) :
    (run M ω S).openS t = listSum M.π ((run M ω S).grant t) + (run M ω S).closeS t :=
  foldl_inv M (fun c => ∀ t, c.openS t = listSum M.π (c.grant t) + c.closeS t)
    (fun c e h => consInv_step M hπ c e h) S (init ω)
    (fun t => by simp [init, listSum_zero]) t

/-- **T8 (clause 2) `run_carryover`.** Hypotheses: `WF_F M.n S`, `t ∈ T`,
`t < n`. -/
theorem run_carryover {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ) {t : ℕ}
    (ht : t ∈ periods M.n) (htn : t < M.n) :
    (run M ω S).openS (t + 1) = (run M ω S).closeS t := by
  have ht1 : t + 1 ∈ periods M.n := by rw [mem_periods] at ht ⊢; omega
  have hbefore := hWF.settle_before_succ ht htn
  obtain ⟨l₁, l₂, rfl, hn₁, hn₂⟩ := split_of_count_eq_one (hWF.once (t + 1) ht1).2
  have hst : Event.settle t ∈ l₁ := mem_left_of_before (by simp) hn₂ hbefore
  obtain ⟨m₁, m₂, rfl⟩ := List.append_of_mem hst
  have hassoc : (m₁ ++ Event.settle t :: m₂) ++ Event.settle (t + 1) :: l₂ =
      m₁ ++ Event.settle t :: (m₂ ++ Event.settle (t + 1) :: l₂) := by simp
  have hct := hWF.count_settle (t := t) (by simp)
  rw [hassoc] at hct
  obtain ⟨ht₁, ht₂⟩ := not_mem_of_count_middle hct.le
  have htm₂ : Event.settle t ∉ m₂ := fun h => ht₂ (by simp [h])
  have htl₂ : Event.settle t ∉ l₂ := fun h => ht₂ (by simp [h])
  -- no settlement strictly between `settle t` and `settle (t+1)`
  have hno : ∀ e ∈ m₂, ¬ e.isSettle := by
    intro e he hse
    obtain ⟨u, rfl⟩ : ∃ u, e = .settle u := by
      cases e <;> simp_all [Event.isSettle]
    have huS : Event.settle u ∈ (m₁ ++ Event.settle t :: m₂) ++ Event.settle (t + 1) :: l₂ := by
      simp [he]
    have hu := hWF.period_of_settle_mem huS
    have hcu := hWF.count_settle huS
    have hut : u ≠ t := fun h => htm₂ (h ▸ he)
    have hut1 : u ≠ t + 1 := fun h => hn₁ (by simp [← h, he])
    rcases Nat.lt_or_gt_of_ne hut with hlt | hgt
    · -- `settle u` before `settle t`: it lies in `m₁`, contradicting once-ness
      have hb := hWF.settle_before hu ht hlt
      rw [hassoc] at hb hcu
      have hm₁ : Event.settle u ∈ m₁ := mem_left_of_before (by simpa using hut) ht₂ hb
      exact not_mem_right_of_mem_left hcu.le hm₁ (by simp [he])
    · -- `settle (t+1)` before `settle u`: it lies in `l₂`, contradicting once-ness
      have hb := hWF.settle_before ht1 hu (by omega)
      have hl₂ : Event.settle u ∈ l₂ := mem_right_of_before hn₁ hb
      exact not_mem_left_of_mem_right hcu.le (List.mem_cons_of_mem _ hl₂) (by simp [he])
  simp only [run, runL, List.foldl_append, List.foldl_cons]
  rw [foldl_openS_frame M (t + 1) l₂ _ (forall_ne_of_not_mem hn₂),
    step_openS_settle_self, foldl_stock_frame M m₂ _ hno, step_stock_settle,
    foldl_closeS_frame M t l₂ _ (forall_ne_of_not_mem htl₂),
    step_closeS_of_ne M _ (by simp), foldl_closeS_frame M t m₂ _ (forall_ne_of_not_mem htm₂),
    step_closeS_settle_self]

/-- **T8 (clause 3) `run_open_one`.** Hypotheses: `WF_F M.n S`, `1 ≤ n`. -/
theorem run_open_one {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ) (hn : 1 ≤ M.n) :
    (run M ω S).openS 1 = ω := by
  have h1 : 1 ∈ periods M.n := by rw [mem_periods]; omega
  obtain ⟨l₁, l₂, rfl, hn₁, hn₂⟩ := split_of_count_eq_one (hWF.once 1 h1).2
  have hno : ∀ e ∈ l₁, ¬ e.isSettle := by
    intro e he hse
    obtain ⟨u, rfl⟩ : ∃ u, e = .settle u := by
      cases e <;> simp_all [Event.isSettle]
    have huS : Event.settle u ∈ l₁ ++ Event.settle 1 :: l₂ := by simp [he]
    have hu := hWF.period_of_settle_mem huS
    have hcu := hWF.count_settle huS
    have hu1 : u ≠ 1 := fun h => hn₁ (h ▸ he)
    have hb := hWF.settle_before h1 hu (by rw [mem_periods] at hu; omega)
    have hl₂ : Event.settle u ∈ l₂ := mem_right_of_before hn₁ hb
    exact not_mem_left_of_mem_right hcu.le (List.mem_cons_of_mem _ hl₂) he
  simp only [run, runL, List.foldl_append, List.foldl_cons]
  rw [foldl_openS_frame M 1 l₂ _ (forall_ne_of_not_mem hn₂), step_openS_settle_self,
    foldl_stock_frame M l₁ _ hno]
  rfl

end T8

/-! ## T9 — request and grant bounds -/

section T9

variable (M : Model I)

/-- The configuration fields of period `t` are those written at `settle t`. -/
theorem run_settled_fields {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ) {t : ℕ}
    (ht : t ∈ periods M.n) :
    ∃ c : Config I,
      (run M ω S).grant t = serial M.π c.stock (c.req t) ∧
      (run M ω S).openS t = c.stock ∧
      (run M ω S).req t = c.req t := by
  have hlb := hWF.lockBeforeSettle t ht
  obtain ⟨l₁, l₂, rfl, _, hn₂⟩ := split_of_count_eq_one (hWF.once t ht).2
  have hl : Event.lock t ∈ l₁ := mem_left_of_before (by simp) hn₂ hlb
  have hcl := (hWF.once t ht).1
  have hl₂ : Event.lock t ∉ l₂ := fun h =>
    not_mem_right_of_mem_left hcl.le hl (List.mem_cons_of_mem _ h)
  refine ⟨runL M ω l₁, ?_, ?_, ?_⟩ <;> simp only [run, runL_append, List.foldl_cons]
  · rw [foldl_grant_frame M t l₂ _ (forall_ne_of_not_mem hn₂), step_grant_settle_self]
  · rw [foldl_openS_frame M t l₂ _ (forall_ne_of_not_mem hn₂), step_openS_settle_self]
  · rw [foldl_req_frame M t l₂ _ (forall_ne_of_not_mem hl₂), step_req_of_ne M _ (by simp)]

/-- **T9 `run_grant_le_req`, `run_total_eq_min`.** Hypotheses: `M.π.Nodup`,
`WF_F M.n S`, `t ∈ T`. -/
theorem run_grant_bounds (hπ : M.π.Nodup) {S : List (Event I)} (hWF : WF_F M.n S)
    (ω : ℕ) {t : ℕ} (ht : t ∈ periods M.n) :
    (∀ i, (run M ω S).grant t i ≤ (run M ω S).req t i) ∧
      listSum M.π ((run M ω S).grant t) =
        min ((run M ω S).openS t) (listSum M.π ((run M ω S).req t)) := by
  obtain ⟨c, hg, ho, hr⟩ := run_settled_fields M hWF ω ht
  rw [hg, ho, hr]
  exact ⟨fun i => serial_le_req M.π c.stock (c.req t) i,
    serial_sum_eq_min M.π hπ c.stock (c.req t)⟩

end T9

/-! ## T10 — collection backed by inventory -/

section T10

variable (M : Model I)

/-- After a schedule ending in `collect`, collections are the per-requester
grant totals over `T`. Hypothesis: `S.getLast? = some collect` (C-b). -/
theorem run_collected {S : List (Event I)} (hlast : S.getLast? = some .collect) (ω : ℕ) :
    (run M ω S).collected =
      fun i => ((periods M.n).map fun t => (run M ω S).grant t i).sum := by
  obtain ⟨ys, rfl⟩ := List.getLast?_eq_some_iff.mp hlast
  simp only [run, runL_concat]
  rfl

omit [DecidableEq I] in
theorem listSum_sum_comm (π : List I) (L : List ℕ) (G : ℕ → I → ℕ) :
    listSum π (fun i => (L.map fun t => G t i).sum) = (L.map fun t => listSum π (G t)).sum := by
  induction π with
  | nil => simp
  | cons j π ih =>
    simp only [listSum_cons, ih]
    rw [← List.sum_map_add]

/-- Telescoping of period totals under T8. -/
theorem run_telescope (hπ : M.π.Nodup) {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ) :
    ∀ k, 1 ≤ k → k ≤ M.n →
      ((periods k).map fun t => listSum M.π ((run M ω S).grant t)).sum =
          ω - (run M ω S).closeS k ∧ (run M ω S).closeS k ≤ ω := by
  intro k
  induction k with
  | zero => intro h; omega
  | succ k ih =>
    intro _ hkn
    have hcons := run_open_eq M hπ ω S (k + 1)
    rcases Nat.eq_zero_or_pos k with rfl | hk
    · have h1 := run_open_one M hWF ω (by omega)
      simp only [Nat.zero_add, periods, List.range'_one, List.map_cons, List.map_nil,
        List.sum_cons, List.sum_nil, Nat.add_zero] at hcons ⊢
      omega
    · obtain ⟨ihs, ihle⟩ := ih hk (by omega)
      have hcar := run_carryover M hWF ω (t := k) (by rw [mem_periods]; omega) (by omega)
      rw [periods_succ, List.map_append, List.sum_append, ihs]
      simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Nat.add_zero]
      omega

/-- **T10 `collection_backed`.** Hypotheses: `M.π.Nodup`, `WF M S`.
If `n ≥ 1`: total collection equals `ω − closeS n`, and `closeS n ≤ ω`.
If `n = 0`: total collection is `0`. -/
theorem collection_backed (hπ : M.π.Nodup) {S : List (Event I)} (hWF : WF M S) (ω : ℕ) :
    (1 ≤ M.n →
      listSum M.π (run M ω S).collected = ω - (run M ω S).closeS M.n ∧
        (run M ω S).closeS M.n ≤ ω) ∧
    (M.n = 0 → listSum M.π (run M ω S).collected = 0) := by
  rw [run_collected M hWF.2.collectLast ω, listSum_sum_comm]
  refine ⟨fun hn => run_telescope M hπ hWF.1 ω M.n hn le_rfl, fun hn => ?_⟩
  rw [hn]
  rfl

end T10

/-! ## T12 and T11 (truthfulness) — receipt causality invariant -/

section Receipts

variable (M : Model I)

/-- The receipt invariant along prefixes `P` of a well-formed schedule. -/
def ReceiptInv (P : List (Event I)) (c : Config I) : Prop :=
  (∀ i t q, Obs.rcpt t q ∈ c.hist i → Event.settle t ∈ P ∧ q = c.grant t i) ∧
  (∀ a ∈ c.audit, Event.settle a.source ∈ P ∧ a.qty = c.grant a.source a.recipient)

theorem receiptInv_prefix {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ) :
    ∀ P R, S = P ++ R → ReceiptInv P (runL M ω P) := by
  refine prefix_induction M ω S ReceiptInv ⟨by simp [init], by simp [init]⟩ ?_
  intro P e R hS ⟨hh, ha⟩
  set c := runL M ω P
  have hP : ∀ x, x ∈ P → x ∈ P ++ [e] := fun x hx => List.mem_append_left _ hx
  cases e with
  | lock t' =>
    refine ⟨fun i t q hm => ?_, fun a hm => ?_⟩
    · simp only [step, List.mem_append, List.mem_singleton, reduceCtorEq, or_false] at hm
      obtain ⟨h1, h2⟩ := hh i t q hm
      exact ⟨hP _ h1, h2⟩
    · obtain ⟨h1, h2⟩ := ha a hm
      exact ⟨hP _ h1, h2⟩
  | settle t' =>
    have heS : Event.settle t' ∈ S := by simp [hS]
    have hc := hWF.count_settle heS
    rw [hS] at hc
    have hnotP : Event.settle t' ∉ P := (not_mem_of_count_middle hc.le).1
    have hgr : ∀ t i, Event.settle t ∈ P → (step M c (.settle t')).grant t i = c.grant t i := by
      intro t i htP
      have hne : Event.settle t' ≠ Event.settle t := fun h => hnotP (h ▸ htP)
      rw [step_grant_of_ne M c hne]
    refine ⟨fun i t q hm => ?_, fun a hm => ?_⟩
    · obtain ⟨h1, h2⟩ := hh i t q hm
      exact ⟨hP _ h1, by rw [hgr t i h1]; exact h2⟩
    · obtain ⟨h1, h2⟩ := ha a hm
      exact ⟨hP _ h1, by rw [hgr _ _ h1]; exact h2⟩
  | deliver j t' =>
    have heS : Event.deliver j t' ∈ S := by simp [hS]
    have hcausal : List.Sublist [.settle t', .deliver j t'] S := hWF.causal _ heS
    have hcd := hWF.count_deliver heS
    rw [hS] at hcausal hcd
    have hset : Event.settle t' ∈ P :=
      mem_left_of_before (by simp) (not_mem_of_count_middle hcd).2 hcausal
    refine ⟨fun i t q hm => ?_, fun a hm => ?_⟩
    · simp only [step, upd] at hm
      by_cases hij : i = j
      · subst hij
        simp only [ite_true, List.mem_append, List.mem_singleton, Obs.rcpt.injEq] at hm
        rcases hm with hm | ⟨rfl, rfl⟩
        · obtain ⟨h1, h2⟩ := hh i t q hm
          exact ⟨hP _ h1, h2⟩
        · exact ⟨hP _ hset, rfl⟩
      · simp only [hij, ite_false] at hm
        obtain ⟨h1, h2⟩ := hh i t q hm
        exact ⟨hP _ h1, h2⟩
    · simp only [step, List.mem_append, List.mem_singleton] at hm
      rcases hm with hm | rfl
      · obtain ⟨h1, h2⟩ := ha a hm
        exact ⟨hP _ h1, h2⟩
      · exact ⟨hP _ hset, rfl⟩
  | collect =>
    exact ⟨fun i t q hm => let h := hh i t q hm; ⟨hP _ h.1, h.2⟩,
      fun a hm => let h := ha a hm; ⟨hP _ h.1, h.2⟩⟩

/-- **T12 `receipt_causal`.** Hypotheses: `WF_F M.n S`; `S = P ++ R`.
If `rcpt t q ∈ hist i` after the prefix `P`, then `settle t ∈ P` and
`q = grant t i` of the complete run. -/
theorem receipt_causal {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ)
    (P R : List (Event I)) (hS : S = P ++ R) (i : I) (t q : ℕ)
    (hm : Obs.rcpt t q ∈ (runL M ω P).hist i) :
    Event.settle t ∈ P ∧ q = (run M ω S).grant t i := by
  obtain ⟨h1, h2⟩ := (receiptInv_prefix M hWF ω P R hS).1 i t q hm
  refine ⟨h1, ?_⟩
  have hc := hWF.count_settle (t := t) (by rw [hS]; exact List.mem_append_left _ h1)
  rw [hS] at hc
  have hR : Event.settle t ∉ R := not_mem_right_of_mem_left hc.le h1
  rw [h2, hS, run, runL_append, foldl_grant_frame M t R _ (forall_ne_of_not_mem hR)]

/-- **T11 (truthfulness) `audit_truthful`.** Hypothesis: `WF_F M.n S`.
Every audit entry reports the final grant of its recipient and period. -/
theorem audit_truthful {S : List (Event I)} (hWF : WF_F M.n S) (ω : ℕ) :
    ∀ a ∈ (run M ω S).audit, a.qty = (run M ω S).grant a.source a.recipient := by
  intro a ha
  exact ((receiptInv_prefix M hWF ω S [] (by simp)).2 a ha).2

end Receipts

/-! ## T11 — audit ordinals, stages, completeness -/

section Audit

variable (M : Model I)

/-- **T11 (ordinals) `audit_ord`.** Hypotheses: none. Ordinals are
`1, …, length` in log order. -/
theorem audit_ord (ω : ℕ) (S : List (Event I)) :
    (run M ω S).audit.map AuditReceipt.ord = List.range' 1 (run M ω S).audit.length := by
  refine foldl_inv M (fun c => c.audit.map AuditReceipt.ord = List.range' 1 c.audit.length)
    ?_ S (init ω) rfl
  intro c e h
  cases e with
  | deliver j t =>
    simp only [step, List.map_append, List.map_cons, List.map_nil, List.length_append,
      List.length_singleton, h]
    rw [List.range'_concat, Nat.one_mul, Nat.add_comm 1]
  | lock _ => exact h
  | settle _ => exact h
  | collect => exact h

/-- Stage/position invariant along an arbitrary event list. -/
theorem audit_stage_inv (ω : ℕ) (P : List (Event I)) :
    (runL M ω P).stage = P.length ∧
    (∀ a ∈ (runL M ω P).audit, ∃ h : a.stage - 1 < P.length,
      1 ≤ a.stage ∧ P[a.stage - 1] = .deliver a.recipient a.source) ∧
    ((runL M ω P).audit.map AuditReceipt.stage).Pairwise (· < ·) := by
  induction P using List.reverseRecOn with
  | nil => exact ⟨rfl, by simp [runL, init], by simp [runL, init]⟩
  | append_singleton P e ih =>
    obtain ⟨hst, hpos, hpw⟩ := ih
    rw [runL_concat]
    have hst' : (step M (runL M ω P) e).stage = (runL M ω P).stage + 1 := by
      cases e <;> rfl
    have hold : ∀ a ∈ (runL M ω P).audit, ∃ h : a.stage - 1 < (P ++ [e]).length,
        1 ≤ a.stage ∧ (P ++ [e])[a.stage - 1] = .deliver a.recipient a.source := by
      intro a ha
      obtain ⟨h, h1, h2⟩ := hpos a ha
      exact ⟨by simp; omega, h1, by rw [List.getElem_append_left h]; exact h2⟩
    refine ⟨by rw [hst', hst, List.length_append, List.length_singleton], ?_, ?_⟩
    · cases e with
      | deliver j t =>
        intro a ha
        simp only [step, List.mem_append, List.mem_singleton] at ha
        rcases ha with ha | rfl
        · exact hold a ha
        · refine ⟨by simp [hst], by simp, ?_⟩
          simp [hst]
      | lock _ => exact hold
      | settle _ => exact hold
      | collect => exact hold
    · cases e with
      | deliver j t =>
        simp only [step, List.map_append, List.map_cons, List.map_nil]
        rw [List.pairwise_append]
        refine ⟨hpw, List.pairwise_singleton _ _, ?_⟩
        intro x hx y hy
        simp only [List.mem_singleton] at hy
        obtain ⟨a, ha, rfl⟩ := List.mem_map.mp hx
        obtain ⟨h, _, _⟩ := hpos a ha
        rw [hy, hst]
        omega
      | lock _ => exact hpw
      | settle _ => exact hpw
      | collect => exact hpw

/-- **T11 (stages) `audit_stages`.** Hypotheses: none. Each audit entry's stage
is the 1-based index in `S` of the delivery event it records, and stages
increase along the log (log order = schedule order). -/
theorem audit_stages (ω : ℕ) (S : List (Event I)) :
    (∀ a ∈ (run M ω S).audit, ∃ h : a.stage - 1 < S.length,
      1 ≤ a.stage ∧ S[a.stage - 1] = .deliver a.recipient a.source) ∧
    ((run M ω S).audit.map AuditReceipt.stage).Pairwise (· < ·) :=
  ⟨(audit_stage_inv M ω S).2.1, (audit_stage_inv M ω S).2.2⟩

/-- Delivery key of an event. -/
def deliverKey : Event I → Option (I × ℕ)
  | .deliver i t => some (i, t)
  | _ => none

/-- Audit key of an entry. -/
def auditKey (a : AuditReceipt I) : I × ℕ := (a.recipient, a.source)

theorem audit_keys (ω : ℕ) (P : List (Event I)) :
    (runL M ω P).audit.map auditKey = P.filterMap deliverKey := by
  induction P using List.reverseRecOn with
  | nil => rfl
  | append_singleton P e ih =>
    rw [runL_concat, List.filterMap_append, ← ih]
    cases e <;> simp [step, deliverKey, auditKey]

/-- **T11 (completeness) `audit_complete`.** Hypotheses: `M.π.Nodup`,
covering `∀ i, i ∈ M.π`, `WF M S`. The audit keys are a permutation of
`π × T`; hence exactly one entry per `(i, t)`, and `|audit| = |π| · n`. -/
theorem audit_complete (hπ : M.π.Nodup) (hcover : ∀ i, i ∈ M.π) {S : List (Event I)}
    (hWF : WF M S) (ω : ℕ) :
    ((run M ω S).audit.map auditKey).Perm (M.π ×ˢ periods M.n) ∧
      (run M ω S).audit.length = M.π.length * M.n := by
  have hkeys : (run M ω S).audit.map auditKey = S.filterMap deliverKey := audit_keys M ω S
  have hnodupS := hWF.1.nodup hWF.2.collectOnce
  have hnodupK : (S.filterMap deliverKey).Nodup := by
    refine List.Nodup.filterMap ?_ hnodupS
    intro a a' b hb hb'
    cases a <;> cases a' <;>
      simp only [deliverKey, Option.mem_def, reduceCtorEq, Option.some.injEq,
        Event.deliver.injEq] at hb hb' ⊢
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj (hb.trans hb'.symm)
    exact ⟨rfl, rfl⟩
  have hmem : ∀ k : I × ℕ, k ∈ S.filterMap deliverKey ↔ k ∈ M.π ×ˢ periods M.n := by
    rintro ⟨i, t⟩
    rw [List.mem_filterMap, List.mem_product]
    constructor
    · rintro ⟨e, he, hk⟩
      cases e <;> simp only [deliverKey, reduceCtorEq, Option.some.injEq,
        Prod.mk.injEq] at hk
      obtain ⟨rfl, rfl⟩ := hk
      exact ⟨hcover _, hWF.1.periodIn _ he⟩
    · rintro ⟨hi, ht⟩
      exact ⟨.deliver i t, hWF.2.deliverAll i hi t ht, rfl⟩
  have hperm : ((run M ω S).audit.map auditKey).Perm (M.π ×ˢ periods M.n) := by
    rw [hkeys]
    exact (List.perm_ext_iff_of_nodup hnodupK (hπ.product (nodup_periods M.n))).mpr hmem
  refine ⟨hperm, ?_⟩
  have := hperm.length_eq
  rw [List.length_map, List.length_product, length_periods] at this
  exact this

end Audit

end IndependentArch.Schedule
