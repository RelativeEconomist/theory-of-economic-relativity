import EconlibEdgeworth
import TERFlagship1.Rationing

namespace TER
open scoped BigOperators

/-- Total unmet quantity of one good, summed over a finite population. -/
def totalShortfall {Agent : Type*} [Fintype Agent] (q y : Agent → ℝ) : ℝ :=
  ∑ i, max (q i - y i) 0

private theorem shortfall_balance {Agent : Type*} [Fintype Agent] (q y : Agent → ℝ) :
    totalShortfall q y = (∑ i, q i) - (∑ i, y i) + totalShortfall y q := by
  unfold totalShortfall
  rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  simpa only [posPart_def, negPart_def, neg_sub] using
    (sub_eq_iff_eq_add.mp (posPart_sub_negPart (q i - y i)))

/-- An aggregate supply cap bounds shortfall regardless of the allocation rule. -/
theorem totalShortfall_ge {Agent : Type*} [Fintype Agent] (q y : Agent → ℝ) (s : ℝ)
    (capacity : (∑ i, y i) ≤ s) : max ((∑ i, q i) - s) 0 ≤ totalShortfall q y := by
  apply max_le
  · rw [shortfall_balance]
    have overfill : 0 ≤ totalShortfall y q := Finset.sum_nonneg fun _ _ => le_max_right _ _
    linarith
  · exact Finset.sum_nonneg fun _ _ => le_max_right _ _

/-- With demand at least supply, the bound is tight exactly under full use and no overfill. -/
theorem totalShortfall_eq_iff {Agent : Type*} [Fintype Agent] (q y : Agent → ℝ) (s : ℝ)
    (capacity : (∑ i, y i) ≤ s) (demand : s ≤ ∑ i, q i) :
    totalShortfall q y = max ((∑ i, q i) - s) 0 ↔ (∑ i, y i) = s ∧ ∀ i, y i ≤ q i := by
  have noOverfill : totalShortfall y q = 0 ↔ ∀ i, y i ≤ q i := by
    unfold totalShortfall
    rw [Finset.sum_eq_zero_iff_of_nonneg (fun i _ => le_max_right (y i - q i) 0)]
    simp
  have overfill : 0 ≤ totalShortfall y q := Finset.sum_nonneg fun _ _ => le_max_right _ _
  rw [max_eq_left (sub_nonneg.mpr demand), shortfall_balance]
  constructor
  · intro tight
    exact ⟨by linarith, noOverfill.mp (by linarith)⟩
  · rintro ⟨full, bounded⟩
    rw [full, noOverfill.mpr bounded, add_zero]

namespace Flagship1

private def realGrants (grants : JointResult) : Fin 2 → ℝ := ![grants.a, grants.b]

/-- Flagship 1 supplies quantities through the already selected requests and the stock cap. -/
theorem two_requests_shortfall (grants : JointResult) (capacity : P_sys grants ≤ 1) :
    1 ≤ totalShortfall (fun _ : Fin 2 => 1) (realGrants grants) := by
  have cap : (∑ i, realGrants grants i) ≤ 1 := by
    simp only [realGrants, Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one]
    exact_mod_cast (show grants.a + grants.b ≤ 1 from capacity)
  have bound := totalShortfall_ge (fun _ : Fin 2 => 1) (realGrants grants) 1 cap
  norm_num [Fin.sum_univ_two] at bound
  exact bound

theorem priority_attains_shortfall :
    totalShortfall (fun _ : Fin 2 => 1) (realGrants (R ⟨.request, .request⟩ ⟨1, .aBeforeB⟩)) = 1 := by
  norm_num [totalShortfall, realGrants, R, Action.units, Fin.sum_univ_two]

end Flagship1

namespace Edgeworth
open EconlibExamples.Equilibrium.CobbDouglasEdgeworth (cdU economy edgeEndow)

private def agentAtQuote (i : Fin 2) : EconlibEdgeworth.AgentSide :=
  ⟨i, ![1, 2], by intro good; fin_cases good <;> norm_num⟩

private noncomputable def firstGoodDemand (i : Fin 2) : ℝ :=
  (EconlibEdgeworth.Dstar (agentAtQuote i)).val 0

private theorem firstGoodDemand_eq : firstGoodDemand = ![2, 5 / 2] := by
  funext i
  fin_cases i <;>
    norm_num [firstGoodDemand, agentAtQuote, EconlibEdgeworth.Dstar, EconlibEdgeworth.demand,
      cdU, show economy.endow = edgeEndow from rfl, edgeEndow, dotProduct, Fin.sum_univ_two]

theorem first_good_totals : (∑ i, firstGoodDemand i) = 9 / 2 ∧ (∑ i, edgeEndow i 0) = 3 := by
  rw [firstGoodDemand_eq]
  norm_num [edgeEndow, Fin.sum_univ_two]

/-- At the fixed quote, Econlib's feasibility test bounds hypothetical allocations. -/
theorem first_good_shortfall (y : EconlibEdgeworth.Alloc) (feasible : economy.Feasible y) :
    3 / 2 ≤ totalShortfall firstGoodDemand (fun i => y i 0) := by
  have excess := feasible.excess_nonpos 0
  change (∑ i, y i 0) - (∑ i, edgeEndow i 0) ≤ 0 at excess
  have bound := totalShortfall_ge firstGoodDemand (fun i => y i 0) _ (sub_nonpos.mp excess)
  rw [first_good_totals.1, first_good_totals.2] at bound
  norm_num at bound
  exact bound

/-- A feasible allocation witnesses sharpness. The exchange model specifies no trade execution. -/
theorem first_good_shortfall_attainable :
    ∃ y : EconlibEdgeworth.Alloc, economy.Feasible y ∧
      totalShortfall firstGoodDemand (fun i => y i 0) = 3 / 2 := by
  let y : EconlibEdgeworth.Alloc := ![![2, 1], ![1, 5 / 4]]
  refine ⟨y, ⟨?_, ?_⟩, ?_⟩
  · intro i good
    fin_cases i <;> fin_cases good <;> norm_num [y]
  · intro good
    change (∑ i : Fin 2, y i good) - (∑ i : Fin 2, edgeEndow i good) ≤ 0
    fin_cases good <;> norm_num [edgeEndow, y, Fin.sum_univ_two]
  · rw [firstGoodDemand_eq]
    norm_num [totalShortfall, y, Fin.sum_univ_two]

end Edgeworth

#print axioms shortfall_balance
#print axioms totalShortfall_ge
#print axioms totalShortfall_eq_iff
#print axioms Flagship1.two_requests_shortfall
#print axioms Flagship1.priority_attains_shortfall
#print axioms Edgeworth.firstGoodDemand_eq
#print axioms Edgeworth.first_good_totals
#print axioms Edgeworth.first_good_shortfall
#print axioms Edgeworth.first_good_shortfall_attainable

end TER
