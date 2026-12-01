/-
Milestone 1 — Serial priority allocation (theorems T1–T5).

Source: independent-architecture-proposal.md, Revision 4, §5.1.
Every hypothesis is an explicit argument. No benchmark data.
-/
import IndependentArch.Allocation.Basic

namespace IndependentArch.Allocation

/-! ### Auxiliary lemmas on list sums (no decidable equality needed) -/

section ListSum

variable {I : Type*}

@[simp] theorem listSum_nil (f : I → ℕ) : listSum [] f = 0 := rfl

@[simp] theorem listSum_cons (i : I) (π : List I) (f : I → ℕ) :
    listSum (i :: π) f = f i + listSum π f := by
  simp [listSum]

theorem listSum_congr {π : List I} {f g : I → ℕ} (h : ∀ j ∈ π, f j = g j) :
    listSum π f = listSum π g := by
  induction π with
  | nil => rfl
  | cons i π ih =>
    simp only [listSum_cons]
    rw [h i (by simp), ih (fun j hj => h j (by simp [hj]))]

theorem listSum_eq_zero {π : List I} {f : I → ℕ} (h : ∀ j ∈ π, f j = 0) :
    listSum π f = 0 := by
  induction π with
  | nil => rfl
  | cons i π ih =>
    rw [listSum_cons, h i (by simp), ih (fun j hj => h j (by simp [hj]))]

end ListSum

variable {I : Type*} [DecidableEq I]

/-! ### Auxiliary lemmas on `serial` -/

theorem serial_cons_apply (i : I) (π : List I) (s : ℕ) (r : I → ℕ) (j : I) :
    serial (i :: π) s r j =
      if j = i then min (r i) s else serial π (s - min (r i) s) r j := rfl

/-- The head of the list receives `min (r i) s`. -/
theorem serial_cons_self (i : I) (π : List I) (s : ℕ) (r : I → ℕ) :
    serial (i :: π) s r i = min (r i) s := by
  simp [serial_cons_apply]

/-- On the tail, the cons case agrees with serving the tail from remaining stock. -/
theorem serial_cons_of_ne {i j : I} (π : List I) (s : ℕ) (r : I → ℕ) (h : j ≠ i) :
    serial (i :: π) s r j = serial π (s - min (r i) s) r j := by
  simp [serial_cons_apply, h]

/-- With zero stock, nobody is granted anything. -/
theorem serial_zero_stock (π : List I) (r : I → ℕ) (j : I) : serial π 0 r j = 0 := by
  induction π with
  | nil => rfl
  | cons i π ih =>
    rw [serial_cons_apply]
    split_ifs <;> simp [ih]

/-- Requesters outside the priority list receive nothing. -/
theorem serial_not_mem {π : List I} {j : I} (hj : j ∉ π) (s : ℕ) (r : I → ℕ) :
    serial π s r j = 0 := by
  induction π generalizing s with
  | nil => rfl
  | cons i π ih =>
    have hji : j ≠ i := fun h => hj (by simp [h])
    rw [serial_cons_of_ne π s r hji]
    exact ih (fun h => hj (by simp [h])) _

/-! ### T1 — request bounds (no `Nodup` needed) -/

/-- **T1 `serial_le_req`.** Hypotheses: none beyond the types. -/
theorem serial_le_req (π : List I) (s : ℕ) (r : I → ℕ) (j : I) :
    serial π s r j ≤ r j := by
  induction π generalizing s with
  | nil => exact Nat.zero_le _
  | cons i π ih =>
    rw [serial_cons_apply]
    split_ifs with h
    · subst h; exact Nat.min_le_left _ _
    · exact ih _

/-! ### T2 — total allocation -/

/-- **T2 `serial_sum_eq_min`.** Hypothesis: `π.Nodup`. -/
theorem serial_sum_eq_min (π : List I) (hπ : π.Nodup) (s : ℕ) (r : I → ℕ) :
    listSum π (serial π s r) = min s (listSum π r) := by
  induction π generalizing s with
  | nil => simp
  | cons i π ih =>
    rw [List.nodup_cons] at hπ
    obtain ⟨hi, hπ'⟩ := hπ
    have htail : listSum π (serial (i :: π) s r) = listSum π (serial π (s - min (r i) s) r) :=
      listSum_congr (fun j hj => serial_cons_of_ne π s r (fun h => hi (h ▸ hj)))
    rw [listSum_cons, htail, ih hπ', listSum_cons, serial_cons_self]
    simp only [Nat.min_def]
    split_ifs <;> omega

/-! ### T3 — conservation -/

/-- **T3 `serial_conservation`.** Hypothesis: `π.Nodup`. -/
theorem serial_conservation (π : List I) (hπ : π.Nodup) (s : ℕ) (r : I → ℕ) :
    s = listSum π (serial π s r) + rem π s r := by
  have h := serial_sum_eq_min π hπ s r
  have hle : listSum π (serial π s r) ≤ s := h ▸ Nat.min_le_left _ _
  unfold rem
  omega

/-- Corollary of T3 (A2 for `serial`). Hypothesis: `π.Nodup`. -/
theorem serial_feasible (π : List I) (hπ : π.Nodup) (s : ℕ) (r : I → ℕ) :
    StockFeasible π s (serial π s r) := by
  unfold StockFeasible
  rw [serial_sum_eq_min π hπ]
  exact Nat.min_le_left _ _

/-! ### T4 — strict priority -/

/-- **T4 `serial_priority`.** Hypotheses: `π.Nodup`; `i` precedes `j` in `π`
(`[i, j] <+ π`); `0 < serial π s r j`. -/
theorem serial_priority (π : List I) (hπ : π.Nodup) (s : ℕ) (r : I → ℕ) (i j : I)
    (hij : [i, j].Sublist π) (hj : 0 < serial π s r j) :
    serial π s r i = r i := by
  induction π generalizing s with
  | nil => cases hij
  | cons k π ih =>
    rw [List.nodup_cons] at hπ
    obtain ⟨hk, hπ'⟩ := hπ
    cases hij with
    | cons _ h' =>
      -- both `i` and `j` lie in the tail, hence differ from `k`
      have hi : i ≠ k := fun h => hk (h ▸ h'.subset (by simp))
      have hj' : j ≠ k := fun h => hk (h ▸ h'.subset (by simp))
      rw [serial_cons_of_ne π s r hi]
      rw [serial_cons_of_ne π s r hj'] at hj
      exact ih hπ' _ h' hj
    | cons_cons _ h' =>
      -- `i = k` is the head; `j` lies in the tail
      have hjmem : j ∈ π := h'.subset (by simp)
      have hj' : j ≠ i := fun h => hk (h ▸ hjmem)
      rw [serial_cons_of_ne π s r hj'] at hj
      rw [serial_cons_self]
      by_contra hne
      have hq : min (r i) s = s := by
        simp only [Nat.min_def] at hne ⊢; split_ifs at hne ⊢ <;> omega
      rw [hq, Nat.sub_self, serial_zero_stock] at hj
      exact Nat.lt_irrefl 0 hj

/-- `serial` satisfies A1, A3 and A4 on `π`. Hypothesis: `π.Nodup`. -/
theorem serial_satisfies_axioms (π : List I) (hπ : π.Nodup) (s : ℕ) (r : I → ℕ) :
    RequestBounded π r (serial π s r) ∧ NonWasteful π s r (serial π s r) ∧
      StrictPriority π r (serial π s r) :=
  ⟨fun j _ => serial_le_req π s r j, serial_sum_eq_min π hπ s r,
    fun i j hij hj => serial_priority π hπ s r i j hij hj⟩

/-! ### T5 — uniqueness -/

/-- **T5 `serial_unique`.** Hypotheses: `π.Nodup`; `g` satisfies A1, A3 and A4
on `π` for `(π, s, r)`. Conclusion: `g` agrees with `serial π s r` on `π`.

Proof (proposal §5.1): A1, A3, A4 force the head grant to equal
`min (r i) s`; the residual problem on the tail with stock `s - min (r i) s`
satisfies the same hypotheses; induct on `π` generalizing `s`. -/
theorem serial_unique (π : List I) (hπ : π.Nodup) (s : ℕ) (r g : I → ℕ)
    (hA1 : RequestBounded π r g) (hA3 : NonWasteful π s r g)
    (hA4 : StrictPriority π r g) :
    ∀ j ∈ π, g j = serial π s r j := by
  induction π generalizing s with
  | nil => intro j hj; cases hj
  | cons i π ih =>
    rw [List.nodup_cons] at hπ
    obtain ⟨hi, hπ'⟩ := hπ
    unfold NonWasteful at hA3
    rw [listSum_cons, listSum_cons] at hA3
    have hgi : g i ≤ r i := hA1 i (by simp)
    -- Step 1: the first grant is forced.
    have hhead : g i = min (r i) s := by
      by_contra hne
      have hlt : g i < r i := by
        simp only [Nat.min_def] at hne hA3; split_ifs at hne hA3 <;> omega
      have htail0 : ∀ j ∈ π, g j = 0 := by
        intro j hj
        by_contra hgj
        have := hA4 i j (List.Sublist.cons_cons i (List.singleton_sublist.mpr hj))
          (Nat.pos_of_ne_zero hgj)
        omega
      rw [listSum_eq_zero htail0] at hA3
      simp only [Nat.min_def] at hne hA3; split_ifs at hne hA3 <;> omega
    -- Step 2: the residual problem satisfies A1, A3, A4.
    have hA1' : RequestBounded π r g := fun j hj => hA1 j (by simp [hj])
    have hA4' : StrictPriority π r g := fun a b hab hb => hA4 a b (hab.cons i) hb
    have hA3' : NonWasteful π (s - min (r i) s) r g := by
      unfold NonWasteful
      rw [hhead] at hA3
      simp only [Nat.min_def] at hA3 ⊢; split_ifs at hA3 ⊢ <;> omega
    have ih' := ih hπ' (s - min (r i) s) hA1' hA3' hA4'
    intro j hj
    rcases List.mem_cons.mp hj with rfl | hjπ
    · rw [serial_cons_self]; exact hhead
    · have hji : j ≠ i := fun h => hi (h ▸ hjπ)
      rw [serial_cons_of_ne π s r hji]
      exact ih' j hjπ

/-- Corollary of T5. Hypotheses: `π.Nodup`; covering `∀ i, i ∈ π`;
`g` satisfies A1, A3, A4. Conclusion: `g = serial π s r`. -/
theorem serial_unique_fun (π : List I) (hπ : π.Nodup) (hcover : ∀ i, i ∈ π)
    (s : ℕ) (r g : I → ℕ)
    (hA1 : RequestBounded π r g) (hA3 : NonWasteful π s r g)
    (hA4 : StrictPriority π r g) :
    g = serial π s r :=
  funext fun j => serial_unique π hπ s r g hA1 hA3 hA4 j (hcover j)

end IndependentArch.Allocation
