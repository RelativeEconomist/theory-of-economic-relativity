/-
Generic list lemmas for once-occurring events and "comes before"
(`[a, b].Sublist S`). No economic content.
-/
import Mathlib

namespace IndependentArch.Schedule.ListLemmas

variable {α : Type*} [DecidableEq α]

theorem split_of_count_eq_one {a : α} {S : List α} (h : S.count a = 1) :
    ∃ l₁ l₂, S = l₁ ++ a :: l₂ ∧ a ∉ l₁ ∧ a ∉ l₂ := by
  have hmem : a ∈ S := List.count_pos_iff.mp (by omega)
  obtain ⟨l₁, l₂, rfl⟩ := List.append_of_mem hmem
  rw [List.count_append, List.count_cons_self] at h
  exact ⟨l₁, l₂, rfl, List.count_eq_zero.mp (by omega), List.count_eq_zero.mp (by omega)⟩

theorem not_mem_of_count_middle {a : α} {l₁ l₂ : List α}
    (h : (l₁ ++ a :: l₂).count a ≤ 1) : a ∉ l₁ ∧ a ∉ l₂ := by
  rw [List.count_append, List.count_cons_self] at h
  exact ⟨List.count_eq_zero.mp (by omega), List.count_eq_zero.mp (by omega)⟩

theorem not_mem_right_of_mem_left {a : α} {l₁ l₂ : List α}
    (h : (l₁ ++ l₂).count a ≤ 1) (ha : a ∈ l₁) : a ∉ l₂ := by
  intro ha₂
  have h₁ := List.count_pos_iff.mpr ha
  have h₂ := List.count_pos_iff.mpr ha₂
  rw [List.count_append] at h
  omega

theorem not_mem_left_of_mem_right {a : α} {l₁ l₂ : List α}
    (h : (l₁ ++ l₂).count a ≤ 1) (ha : a ∈ l₂) : a ∉ l₁ :=
  fun ha₁ => not_mem_right_of_mem_left h ha₁ ha

omit [DecidableEq α] in
/-- If `a` comes before `b`, and `b` occurs only at the split point, then `a`
lies strictly to the left. -/
theorem mem_left_of_before {a b : α} {l₁ l₂ : List α} (hab : a ≠ b) (hb : b ∉ l₂)
    (h : List.Sublist [a, b] (l₁ ++ b :: l₂)) : a ∈ l₁ := by
  induction l₁ with
  | nil =>
    exfalso
    simp only [List.nil_append] at h
    cases h with
    | cons _ h' => exact hb (h'.subset (by simp))
    | cons_cons _ _ => exact hab rfl
  | cons x l₁ ih =>
    rw [List.cons_append] at h
    cases h with
    | cons _ h' => exact List.mem_cons_of_mem _ (ih h')
    | cons_cons _ _ => simp

omit [DecidableEq α] in
/-- If `a` comes before `b`, and `a` does not occur left of the split point,
then `b` lies strictly to the right. -/
theorem mem_right_of_before {a b : α} {l₁ l₂ : List α} (ha : a ∉ l₁)
    (h : List.Sublist [a, b] (l₁ ++ a :: l₂)) : b ∈ l₂ := by
  induction l₁ with
  | nil =>
    simp only [List.nil_append] at h
    cases h with
    | cons _ h' => exact h'.subset (by simp)
    | cons_cons _ h' => exact List.singleton_sublist.mp h'
  | cons x l₁ ih =>
    rw [List.cons_append] at h
    cases h with
    | cons _ h' => exact ih (fun h => ha (List.mem_cons_of_mem _ h)) h'
    | cons_cons _ _ => exact (ha (by simp)).elim

/-- "Comes before" is transitive through an element that occurs exactly once. -/
theorem before_trans {a b c : α} {S : List α} (hab : a ≠ b) (hb : S.count b = 1)
    (h₁ : List.Sublist [a, b] S) (h₂ : List.Sublist [b, c] S) : List.Sublist [a, c] S := by
  obtain ⟨l₁, l₂, rfl, hb₁, hb₂⟩ := split_of_count_eq_one hb
  have ha : a ∈ l₁ := mem_left_of_before hab hb₂ h₁
  have hc : c ∈ l₂ := mem_right_of_before hb₁ h₂
  exact (List.singleton_sublist.mpr ha).append
    (List.singleton_sublist.mpr (List.mem_cons_of_mem b hc))

end IndependentArch.Schedule.ListLemmas
