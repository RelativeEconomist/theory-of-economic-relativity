/-
TER v0.6.0 §§5.1, 5.3, 5.7 (`theory/academic.md`) for Econlib's Cobb–Douglas Edgeworth box.
Econlib d7bd947 supplies the economy and its equilibrium theorems. TER's interfaces are unchanged.
Econlib's assumptions: two consumers, two goods, tastes `x₀^½ x₁^½`, endowments (2,1) and (1,2),
nonnegative prices not all zero, free-goods clearing.
TER-side assumptions: E1 each consumer observes the price before choosing and knows its own
endowment; E2 prices are positive at selection (so `D` is total).
No trading, rationing or price-adjustment mechanism: `R` only records aggregate excess demand.
-/
import EconlibExamples.Equilibrium.CobbDouglasEdgeworth
import TERFlagship1.TER

namespace EconlibEdgeworth
open Econlib.Equilibrium Econlib.Preferences Econlib.Optimization Matrix
open EconlibExamples.Equilibrium.CobbDouglasEdgeworth

abbrev Bundle := Fin 2 → ℝ
abbrev Alloc := Fin 2 → Bundle

/-- Agent-side tuple at selection: consumer `a` (objective `G_a`: tastes `cdU`) and
`M_a`: the observed price `p` (E1), positive (E2). -/
structure AgentSide where
  (a : Fin 2) (p : Bundle) (hp : ∀ l, 0 < p l)

/-- `F̂_a`: the budget set at the observed price and own endowment. -/
def Fhat (b : AgentSide) (x : Bundle) : Prop := x ∈ economy.budgetSet b.p b.a

/-- `V_a`: Cobb–Douglas utility. -/
noncomputable def V (_ : AgentSide) : Bundle → ℝ := cdU.uTotal

/-- The §5.1 maximizing rule; its argmax is Econlib's demand set. -/
def Maximizes (D : TER.DecisionProcess AgentSide Bundle Fhat) : Prop :=
  ∀ b, (D b).val ∈ argmaxRel (preferenceOfRealUtility (V b)) {x | Fhat b x}

/-- Econlib's closed-form demand at the observed price and own endowment wealth. -/
noncomputable def demand (b : AgentSide) : Bundle :=
  fun l => (cdU.α l / ∑ i, cdU.α i) * (b.p ⬝ᵥ economy.endow b.a) / b.p l

theorem demand_eq (b : AgentSide) : economy.demand b.p b.a = {demand b} :=
  economy.demand_eq_singleton_of_cobbDouglas (by norm_num) b.a cdU rfl b.hp
    (Finset.sum_pos (fun l _ => mul_pos (b.hp l) (edgeEndow_pos b.a l)) Finset.univ_nonempty)

/-- A maximizing decision process exists, so `Maximizes` is not vacuous. -/
noncomputable def Dstar : TER.DecisionProcess AgentSide Bundle Fhat := fun b =>
  ⟨demand b, (show demand b ∈ economy.demand b.p b.a by rw [demand_eq b]; rfl).1⟩

theorem Dstar_maximizes : Maximizes Dstar := fun b =>
  show demand b ∈ economy.demand b.p b.a by rw [demand_eq b]; rfl

/-- Joint `R` (Model 5.3): selected bundles and objective endowments `F` give aggregate
excess demand. It records the joint result only. -/
def R (C F : Alloc) : Bundle := fun l => (∑ a, C a l) - (∑ a, F a l)

/-- §5.7 candidate configuration: a price and selected bundles. -/
structure Candidate where
  (p : Bundle) (C : Alloc)

def PriceAdmissible (w : Candidate) : Prop := (∀ l, 0 ≤ w.p l) ∧ ∃ l, 0 < w.p l
def Optimal (w : Candidate) : Prop := ∀ a,
  w.C a ∈ argmaxRel (preferenceOfRealUtility cdU.uTotal) (economy.budgetSet w.p a)
def Clears (w : Candidate) : Prop := (∀ l, (TER.realize R w.C edgeEndow).Y l ≤ 0) ∧
  w.p ⬝ᵥ (TER.realize R w.C edgeEndow).Y = 0
def Equilibrium (w : Candidate) : Prop := PriceAdmissible w ∧ Optimal w ∧ Clears w

/-- **TER equilibrium = Econlib Walrasian equilibrium.** -/
theorem equilibrium_iff_walrasian (w : Candidate) :
    Equilibrium w ↔ ∃ W : economy.WalrasianEquilibrium, W.price = w.p ∧ W.alloc = w.C := by
  constructor
  · rintro ⟨⟨hc, hne⟩, ho, hx, hv⟩
    exact ⟨⟨w.p, w.C, hc, hne, ho, ⟨hx, hv⟩⟩, rfl, rfl⟩
  · obtain ⟨p, C⟩ := w
    rintro ⟨W, rfl, rfl⟩
    exact ⟨⟨W.price_cone, W.price_ne⟩, W.isOptimal, W.clears.excess_nonpos, W.clears.value_zero⟩

/-- **Equilibrium price determination.** The TER equilibrium set is the price ray `t • (1,1)`
with the allocation `(3/2, 3/2)` for each consumer. -/
theorem equilibrium_iff_ray (w : Candidate) :
    Equilibrium w ↔ (∃ t : ℝ, 0 < t ∧ w.p = t • edgePrice) ∧ w.C = edgeAlloc := by
  rw [equilibrium_iff_walrasian]
  constructor
  · rintro ⟨W, hp, hC⟩
    obtain ⟨⟨t, ht, hWp⟩, hWa⟩ := edgeworth_unique W
    exact ⟨⟨t, ht, hp ▸ hWp⟩, hC ▸ hWa⟩
  · rintro ⟨⟨t, ht, hp⟩, hC⟩
    obtain ⟨W, hWp, hWa⟩ := edgeworth_price_ray_isEquilibrium ht
    exact ⟨W, hWp.trans hp.symm, hWa.trans hC.symm⟩

/-- **Selection = equilibrium allocation.** At an equilibrium price, every maximizing TER
decision process selects the consumer's equilibrium bundle. -/
theorem selection_eq_equilibrium {D : TER.DecisionProcess AgentSide Bundle Fhat}
    (hD : Maximizes D) {w : Candidate} (hw : Equilibrium w) (b : AgentSide) (hb : b.p = w.p) :
    (D b).val = w.C b.a := by
  have h1 : (D b).val ∈ economy.demand b.p b.a := hD b
  have h2 : w.C b.a ∈ economy.demand b.p b.a := hb ▸ hw.2.1 b.a
  rw [demand_eq b] at h1 h2
  exact h1.trans h2.symm

/-- **Joint realization at equilibrium.** Excess demand is exactly zero. -/
theorem equilibrium_realization {w : Candidate} (hw : Equilibrium w) :
    (TER.realize R w.C edgeEndow).Y = 0 := by
  obtain ⟨-, hC⟩ := (equilibrium_iff_ray w).1 hw
  show R w.C edgeEndow = 0
  rw [hC]; exact edgeworth_aggregateExcess_zero

/-- **Budgets are not resources.** At price (1,1) both consumers can afford (3,0),
but the joint selection violates the objective endowment, so the market does not clear. -/
theorem budget_feasible_not_clearing :
    ∃ w : Candidate, PriceAdmissible w ∧ (∀ a, w.C a ∈ economy.budgetSet w.p a) ∧ ¬ Clears w := by
  refine ⟨⟨edgePrice, fun _ => ![3, 0]⟩, ⟨fun l => ?_, 0, by simp [edgePrice]⟩, fun a => ?_, ?_⟩
  · fin_cases l <;> simp [edgePrice]
  · fin_cases a <;> simp [economy, edgePrice, edgeEndow, dotProduct, Fin.sum_univ_two] <;>
      norm_num [Fin.forall_fin_two]
  · rintro ⟨hx, -⟩
    have := hx 0
    simp [TER.realize, R, edgeEndow, Fin.sum_univ_two] at this
    norm_num at this

end EconlibEdgeworth

-- Axiom audit: expect only propext, Classical.choice, Quot.sound.
#print axioms EconlibEdgeworth.demand_eq
#print axioms EconlibEdgeworth.Dstar_maximizes
#print axioms EconlibEdgeworth.equilibrium_iff_walrasian
#print axioms EconlibEdgeworth.equilibrium_iff_ray
#print axioms EconlibEdgeworth.selection_eq_equilibrium
#print axioms EconlibEdgeworth.equilibrium_realization
#print axioms EconlibEdgeworth.budget_feasible_not_clearing
