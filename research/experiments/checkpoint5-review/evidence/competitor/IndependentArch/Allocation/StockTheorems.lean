/-
Remaining general allocation theorems T6 and T7 (proposal §5.1).
Reuses `serial`, `listSum`, `StockFeasible` and the auxiliary lemmas of
`IndependentArch.Allocation.Theorems`. No benchmark data.
-/
import IndependentArch.Allocation.Theorems

namespace IndependentArch.Allocation

variable {I : Type*} [DecidableEq I]

/-! ### T6 — monotonicity in stock -/

/-- **T6 `serial_monotone_stock`.** Hypothesis: `s ≤ s'`. (No `Nodup` needed.)
Key step: remaining stock `s - min (r i) s` is monotone in `s`. -/
theorem serial_monotone_stock (π : List I) (r : I → ℕ) {s s' : ℕ} (hs : s ≤ s') (j : I) :
    serial π s r j ≤ serial π s' r j := by
  induction π generalizing s s' with
  | nil => exact le_rfl
  | cons i π ih =>
    rw [serial_cons_apply, serial_cons_apply]
    split_ifs
    · exact min_le_min_left _ hs
    · apply ih
      simp only [Nat.min_def]
      split_ifs <;> omega

/-! ### T7 — stock-one exclusivity -/

/-- The unit request of requester `i` alone: `𝟙_i`. -/
def unitReq (i : I) : I → ℕ := fun j => if j = i then 1 else 0

/-- **T7 (clause 1) `serial_stock_one_singleton`.** Hypothesis: `i ∈ π`.
With stock 1, a lone unit request is filled: `serial π 1 𝟙_i = 𝟙_i`.
(No `Nodup` needed; the request cap `κ = 1` is respected since `𝟙_i ≤ 1`.) -/
theorem serial_stock_one_singleton (π : List I) {i : I} (hi : i ∈ π) :
    serial π 1 (unitReq i) = unitReq i := by
  funext j
  induction π with
  | nil => cases hi
  | cons k π ih =>
    rw [serial_cons_apply]
    by_cases hki : k = i
    · subst hki
      split_ifs with hjk
      · subst hjk; simp [unitReq]
      · simp [unitReq, hjk, serial_zero_stock]
    · have hkπ : i ∈ π := by
        rcases List.mem_cons.mp hi with h | h
        · exact absurd h.symm hki
        · exact h
      have hq : min (unitReq i k) 1 = 0 := by simp [unitReq, hki]
      split_ifs with hjk
      · subst hjk; rw [hq]; simp [unitReq, hki]
      · rw [hq, Nat.sub_zero]; exact ih hkπ

omit [DecidableEq I] in
/-- Two distinct members of `π` contribute both of their values to the list sum. -/
theorem add_le_listSum {π : List I} {a b : I} (hab : a ≠ b) (ha : a ∈ π) (hb : b ∈ π)
    (g : I → ℕ) : g a + g b ≤ listSum π g := by
  have single : ∀ {x : I} {l : List I}, x ∈ l → g x ≤ listSum l g := by
    intro x l hx
    induction l with
    | nil => cases hx
    | cons k l ih =>
      rw [listSum_cons]
      rcases List.mem_cons.mp hx with rfl | h
      · omega
      · have := ih h; omega
  induction π with
  | nil => cases ha
  | cons k π ih =>
    rw [listSum_cons]
    rcases List.mem_cons.mp ha with rfl | ha'
    · have hb' : b ∈ π := by
        rcases List.mem_cons.mp hb with h | h
        · exact absurd h.symm hab
        · exact h
      have := single hb'; omega
    · rcases List.mem_cons.mp hb with rfl | hb'
      · have := single ha'; omega
      · have := ih ha' hb'; omega

omit [DecidableEq I] in
/-- **T7 (clause 2) `stock_one_not_both`.** Hypotheses: `a ≠ b`, `a ∈ π`,
`b ∈ π`, and `g` satisfies A2 with stock 1. Then `a` and `b` cannot both
receive one unit. (No `Nodup` needed.) -/
theorem stock_one_not_both (π : List I) {a b : I} (hab : a ≠ b) (ha : a ∈ π) (hb : b ∈ π)
    (g : I → ℕ) (hA2 : StockFeasible π 1 g) : ¬ (g a = 1 ∧ g b = 1) := by
  rintro ⟨h1, h2⟩
  have := add_le_listSum hab ha hb g
  unfold StockFeasible at hA2
  omega

/-- Corollary of T7 clause 2 for the serial rule. Hypotheses: `π.Nodup`,
`a ≠ b`, `a ∈ π`, `b ∈ π`; any request profile `r`. -/
theorem serial_stock_one_not_both (π : List I) (hπ : π.Nodup) {a b : I} (hab : a ≠ b)
    (ha : a ∈ π) (hb : b ∈ π) (r : I → ℕ) :
    ¬ (serial π 1 r a = 1 ∧ serial π 1 r b = 1) :=
  stock_one_not_both π hab ha hb _ (serial_feasible π hπ 1 r)

end IndependentArch.Allocation
