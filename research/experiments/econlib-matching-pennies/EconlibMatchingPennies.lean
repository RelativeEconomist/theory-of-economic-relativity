/-
TER v0.6.0 §§5.1, 5.3, 5.7 (`theory/academic.md`) for one-shot, two-player matching pennies.
Econlib d7bd947 supplies the game and its mixed-Nash theorems. TER's interfaces are unchanged.
Assumptions, all explicit:
  A1 Econlib's `matchingPennies` (payoff ±1); one play (`H`); fixed game conditions `F = ()`.
  A2 `F̂_i = {heads, tails}`.
  A3 Independent mixing: the joint law of the draws is the product of the marginals `σ_i`.
Out of scope: executing the draw (no sampler, no measure theory).
-/
import EconlibExamples.GameTheory.MatchingPennies
import TERFlagship1.TER

namespace EconlibMatchingPennies
open Econlib.GameTheory EconlibExamples.GameTheory.MatchingPennies

abbrev Dist := stdSimplex ℝ (Fin 2)

/-- Agent-side tuple at selection: identity, belief `M_i` about the opponent's mixed
strategy, and the action-valued draw `u^D_i`. -/
structure AgentSide where
  (i : Fin 2) (belief : Dist) (draw : Fin 2)

/-- A2: both actions are perceived feasible. -/
def Fhat (_ : AgentSide) (_ : Fin 2) : Prop := True

/-- `D_i` returns its draw; the declared law of the draw is the mixed strategy `σ_i`. -/
def D : TER.DecisionProcess AgentSide (Fin 2) Fhat := fun b => ⟨b.draw, trivial⟩

/-- Joint `R` (Model 5.3): selected pure actions and `F` give the payoff pair. -/
def R (s : matchingPennies.ActionProfile) (_ : Unit) : Fin 2 → ℝ :=
  fun i => matchingPennies.payoff i s

/-- Pure profile in which `i` plays `a` and the opponent plays `a'`. -/
def pp (i a a' : Fin 2) : matchingPennies.ActionProfile := fun k => if k = i then a else a'

/-- `V_i(a; β)`: expected payoff of pure action `a` under belief `β`, settled by `R`. -/
noncomputable def V (i a : Fin 2) (β : Dist) : ℝ := ∑ a', β a' * R (pp i a a') () i

/-- Expected valuation of a mixed strategy `q` under belief `β`. -/
noncomputable def EV (i : Fin 2) (q β : Dist) : ℝ := ∑ a, q a * V i a β

/-- Mixed profile in which `i` plays `q` and the opponent plays `β`. -/
def mp (i : Fin 2) (q β : Dist) : matchingPennies.MixedStrategy := fun k => if k = i then q else β

/-- §5.7 candidate configuration: strategies `σ` and beliefs `β`, independently. -/
structure Candidate where
  (σ : matchingPennies.MixedStrategy) (β : Fin 2 → Dist)

def BeliefConsistent (w : Candidate) : Prop := ∀ i, w.β i = w.σ (otherFin2 i)
def Optimal (w : Candidate) : Prop := ∀ i (q : Dist), EV i q (w.β i) ≤ EV i (w.σ i) (w.β i)
def Equilibrium (w : Candidate) : Prop := BeliefConsistent w ∧ Optimal w

/-- **Selection law.** Pushing the draw law `σ_i` through `D_i` gives `σ_i`. -/
theorem selection_law (b : AgentSide) (σi : Dist) (a : Fin 2) :
    ∑ u, σi u * (if (D { b with draw := u }).val = a then 1 else 0) = σi a := by
  simp [D]

/-- **Expected settlement.** Under A3, the expected `R` payoff of the joint selection is
Econlib's expected payoff. -/
theorem expected_settlement (σ : matchingPennies.MixedStrategy) (β : Fin 2 → Dist) (i : Fin 2) :
    ∑ u : matchingPennies.ActionProfile, (∏ j, σ j (u j)) *
      (TER.realize R (fun k => (D ⟨k, β k, u k⟩).val) ()).Y i =
      matchingPennies.expectedPayoff i σ :=
  (matchingPennies.expectedPayoff_eq_sum i σ).symm

/-- **Expected-payoff bridge.** `EV` under belief `β` is Econlib's expected payoff when
the opponent plays `β`. -/
theorem EV_eq_expectedPayoff (i : Fin 2) (q β : Dist) :
    EV i q β = matchingPennies.expectedPayoff i (mp i q β) := by
  fin_cases i
  · rw [show ((⟨0, _⟩ : Fin 2) : matchingPennies.Player) = p0 from rfl, expectedPayoff_p0_closed]
    simp [EV, V, R, pp, mp, Fin.sum_univ_two]; ring
  · rw [show ((⟨1, _⟩ : Fin 2) : matchingPennies.Player) = p1 from rfl, expectedPayoff_p1_closed]
    simp [EV, V, R, pp, mp, Fin.sum_univ_two]; ring

/-- Under consistent belief, `EV` is Econlib's payoff after `i` alone deviates to `q`. -/
theorem EV_consistent (σ : matchingPennies.MixedStrategy) (i : Fin 2) (q : Dist) :
    EV i q (σ (otherFin2 i)) = matchingPennies.expectedPayoff i (Function.update σ i q) := by
  rw [EV_eq_expectedPayoff]; congr 1
  funext k; fin_cases i <;> fin_cases k <;> rfl

/-- **§5.7 equilibrium.** Belief consistency and optimality against mixed deviations hold
exactly at the uniform profile with uniform beliefs. -/
theorem equilibrium_iff_uniform (w : Candidate) :
    Equilibrium w ↔ w.σ = uniformProfile ∧ ∀ i, w.β i = uniformAction := by
  constructor
  · rintro ⟨hc, ho⟩
    have hN : FiniteStrategicGame.IsMixedNash w.σ := by
      rw [FiniteStrategicGame.isMixedNash_iff]; intro i q
      have h := ho i q
      rwa [hc i, EV_consistent, EV_consistent, Function.update_eq_self] at h
    have hσ := matchingPennies_mixed_nash_unique w.σ hN
    exact ⟨hσ, fun i => by rw [hc i, hσ]; rfl⟩
  · rintro ⟨hσ, hβ⟩
    have hc : BeliefConsistent w := fun i => by rw [hβ i, hσ]; rfl
    refine ⟨hc, fun i q => ?_⟩
    rw [hc i, EV_consistent, EV_consistent, Function.update_eq_self, hσ]
    exact (FiniteStrategicGame.isMixedNash_iff _).1 matchingPennies_uniform_is_mixed_nash i q

end EconlibMatchingPennies

-- Axiom audit: expect only propext, Classical.choice, Quot.sound.
#print axioms EconlibMatchingPennies.selection_law
#print axioms EconlibMatchingPennies.expected_settlement
#print axioms EconlibMatchingPennies.EV_eq_expectedPayoff
#print axioms EconlibMatchingPennies.EV_consistent
#print axioms EconlibMatchingPennies.equilibrium_iff_uniform
