/-
TER v0.6.0 Model 5.1 (`theory/academic.md` §5.1) for a Cobb–Douglas consumer.
Econlib d7bd947 supplies the demand theorem. TER's `DecisionProcess` is used unchanged.
Economic assumptions, each an explicit hypothesis or structure field:
  E1 `0 < L` goods.  E2 Cobb–Douglas weights `α l > 0` (`CobbDouglasUtility`).
  E3 perceived prices `p l > 0`.  E4 perceived wealth `w > 0`.
  E5 bundles are nonnegative and must satisfy the perceived budget.
-/
import Econlib.Equilibrium.CobbDouglasDemand
import TERFlagship1.TER

namespace EconlibCobbDouglas
open Econlib.Preferences Econlib.Optimization Econlib.Equilibrium

/-- Action space `𝒜`: commodity bundles. -/
abbrev Bundle (L : ℕ) := Fin L → ℝ

/-- `M`: perceived prices and wealth, with E3 and E4. -/
structure Perceived (L : ℕ) where
  (p : Bundle L) (w : ℝ)
  (p_pos : ∀ l, 0 < p l) (w_pos : 0 < w)

/-- Agent-side tuple: objective `G` (tastes, E2) and model `M`. `H` is the single
period; the draw `u^D` is omitted (deterministic rule). -/
structure AgentSide (L : ℕ) where
  (G : CobbDouglasUtility L) (M : Perceived L)

/-- `F` (Model 5.2): actual prices and wealth. Not an input to `D`. -/
structure Actual (L : ℕ) where
  (p : Bundle L) (w : ℝ)

variable {L : ℕ}

/-- `F̂`: the perceived budget set (E5). It reads `M` only. -/
def Fhat (b : AgentSide L) (x : Bundle L) : Prop := x ∈ budgetSetAt b.M.p b.M.w

/-- Objective feasibility: the budget set at actual prices and wealth. -/
def ObjFeasible (f : Actual L) (x : Bundle L) : Prop := x ∈ budgetSetAt f.p f.w

/-- `v = V(· | G, M, H)`: Cobb–Douglas utility. -/
noncomputable def V (b : AgentSide L) : Bundle L → ℝ := b.G.uTotal

/-- The §5.1 maximizing rule: `C ∈ argmax_{F̂} v`. -/
def Maximizes (D : TER.DecisionProcess (AgentSide L) (Bundle L) Fhat) : Prop :=
  ∀ b, (D b).val ∈ argmaxRel (preferenceOfRealUtility (V b)) {x | Fhat b x}

/-- Econlib's closed-form demand at the perceived prices and wealth. -/
noncomputable def demand (b : AgentSide L) : Bundle L :=
  fun l => (b.G.α l / ∑ i, b.G.α i) * b.M.w / b.M.p l

/-- Econlib's theorem on the TER agent side (reused, not reproved). -/
theorem argmax_eq (hL : 0 < L) (b : AgentSide L) :
    argmaxRel (preferenceOfRealUtility (V b)) {x | Fhat b x} = {demand b} :=
  b.G.argmaxRel_budgetSetAt hL b.M.p_pos b.M.w_pos

/-- A maximizing decision process exists, so `Maximizes` is not vacuous. -/
noncomputable def Dstar (hL : 0 < L) : TER.DecisionProcess (AgentSide L) (Bundle L) Fhat :=
  fun b => ⟨demand b, (show demand b ∈ argmaxRel _ {x | Fhat b x} by rw [argmax_eq hL b]; rfl).1⟩

theorem Dstar_maximizes (hL : 0 < L) : Maximizes (Dstar hL) := fun b => by
  show demand b ∈ _; rw [argmax_eq hL b]; rfl

variable {D : TER.DecisionProcess (AgentSide L) (Bundle L) Fhat}

/-- **Selection equals demand.** -/
theorem selection_eq_demand (hL : 0 < L) (hD : Maximizes D) (b : AgentSide L) :
    (D b).val = demand b := by
  simpa [argmax_eq hL b] using hD b

/-- **Selection is optimal and unique within `F̂`.** No ties need resolving. -/
theorem selection_optimal_unique (hL : 0 < L) (hD : Maximizes D) (b : AgentSide L) :
    Fhat b (D b).val ∧ (∀ y, Fhat b y → V b y ≤ V b (D b).val) ∧
      ∀ x, Fhat b x → (∀ y, Fhat b y → V b y ≤ V b x) → x = (D b).val := by
  refine ⟨TER.selection_mem D b, (hD b).2, fun x hx hmax => ?_⟩
  have h : x ∈ ({demand b} : Set _) := by rw [← argmax_eq hL b]; exact ⟨hx, hmax⟩
  exact h.trans (selection_eq_demand hL hD b).symm

/-- **Objective affordability under correct perception** (any `D`, via `C ∈ F̂`). -/
theorem selection_objectively_affordable (b : AgentSide L) (f : Actual L)
    (hp : b.M.p = f.p) (hw : b.M.w = f.w) : ObjFeasible f (D b).val := by
  simpa [Fhat, ObjFeasible, hp, hw] using TER.selection_mem D b

/-- **`F̂` and objective feasibility differ.** With wealth overestimated (2 against 1),
every maximizing selection is objectively unaffordable. -/
theorem misperception_unaffordable {D : TER.DecisionProcess (AgentSide 1) (Bundle 1) Fhat}
    (hD : Maximizes D) : ∃ b : AgentSide 1, ∃ f : Actual 1,
      b.M.p = f.p ∧ ¬ ObjFeasible f (D b).val := by
  let b : AgentSide 1 := ⟨⟨fun _ => 1, fun _ => one_pos⟩, ⟨fun _ => 1, 2, fun _ => one_pos, two_pos⟩⟩
  refine ⟨b, ⟨fun _ => 1, 1⟩, rfl, fun h => ?_⟩
  rw [selection_eq_demand Nat.one_pos hD b] at h
  norm_num [ObjFeasible, demand, b, dotProduct] at h

end EconlibCobbDouglas

-- Axiom audit: expect only propext, Classical.choice, Quot.sound.
#print axioms EconlibCobbDouglas.argmax_eq
#print axioms EconlibCobbDouglas.Dstar_maximizes
#print axioms EconlibCobbDouglas.selection_eq_demand
#print axioms EconlibCobbDouglas.selection_optimal_unique
#print axioms EconlibCobbDouglas.selection_objectively_affordable
#print axioms EconlibCobbDouglas.misperception_unaffordable
