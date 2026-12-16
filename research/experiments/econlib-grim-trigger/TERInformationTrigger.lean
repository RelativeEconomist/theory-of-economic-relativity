import EconlibGrimTrigger
import TERFlagship1.Rationing

namespace TER.InformationTrigger

/-- A1: Folding the actual updates accumulates the initial and report triggers. -/
theorem fold_trigger {State Report : Type} {U : State → Report → State}
    {b : State → Bool} {P : Report → Bool}
    (absorbing : ∀ x r, b (U x r) = (b x || P r)) (x : State) (reports : List Report) :
    b (reports.foldl U x) = (b x || reports.any P) := by
  induction reports generalizing x with
  | nil => simp
  | cons report reports ih => simp [ih, absorbing, Bool.or_assoc]

/-- Only the Boolean test is invariant under permutations of incorporated reports. -/
theorem fold_trigger_perm {State Report : Type} {U : State → Report → State}
    {b : State → Bool} {P : Report → Bool}
    (absorbing : ∀ x r, b (U x r) = (b x || P r)) (x : State)
    {reports other : List Report} (perm : reports.Perm other) :
    b (reports.foldl U x) = b (other.foldl U x) := by
  rw [fold_trigger absorbing, fold_trigger absorbing, perm.any_eq]

/-- A4: This cut uses an ordered decision stage for one trace and one recipient. -/
def triggersBefore {Agent Report : Type} [DecidableEq Agent] (P : Report → Bool)
    (i : Agent) (decision : Nat) (d : Delivery Agent Report) : Bool :=
  decide (d.recipient = i ∧ d.stage < decision) && P d.report

private theorem any_reportsBefore {Agent Report : Type} [DecidableEq Agent]
    (P : Report → Bool) (i : Agent) (decision : Nat) (deliveries : List (Delivery Agent Report)) :
    (reportsBefore deliveries i decision).any P = deliveries.any (triggersBefore P i decision) := by
  induction deliveries with
  | nil => rfl
  | cons d ds ih =>
    by_cases available : d.recipient = i ∧ d.stage < decision <;>
      simp [reportsBefore, triggersBefore, available, ← ih]

private theorem any_with_designated_report {Agent Report : Type} [DecidableEq Agent]
    (P : Report → Bool) (i : Agent) (decision : Nat)
    (pre post : List (Delivery Agent Report)) (d : Delivery Agent Report) :
    (reportsBefore (pre ++ d :: post) i decision).any P =
      ((pre ++ post).any (triggersBefore P i decision) || triggersBefore P i decision d) := by
  rw [any_reportsBefore]
  simp [Bool.or_assoc, Bool.or_comm]

/-- The two traces use the same decision factorization (A2). The background trigger (A3)
includes the initial state and every eligible report except the designated one. -/
theorem selection_ne_iff {State Report Agent Action : Type} [DecidableEq Agent]
    {U : State → Report → State} {b : State → Bool} {P : Report → Bool}
    {D : State → Action} {a0 a1 : Action}
    (absorbing : ∀ x r, b (U x r) = (b x || P r))
    (factor : ∀ x, D x = if b x then a1 else a0) (distinct : a0 ≠ a1)
    (i : Agent) {x0 x1 : State} {t0 t1 : Nat} {d0 d1 : Delivery Agent Report}
    {pre0 post0 pre1 post1 : List (Delivery Agent Report)}
    (sameBackground : (b x0 || (pre0 ++ post0).any (triggersBefore P i t0)) =
      (b x1 || (pre1 ++ post1).any (triggersBefore P i t1))) :
    D ((reportsBefore (pre0 ++ d0 :: post0) i t0).foldl U x0) ≠
      D ((reportsBefore (pre1 ++ d1 :: post1) i t1).foldl U x1) ↔
    (b x0 || (pre0 ++ post0).any (triggersBefore P i t0)) = false ∧
      (triggersBefore P i t0 d0 ^^ triggersBefore P i t1 d1) = true := by
  have reversed : a1 ≠ a0 := Ne.symm distinct
  simp only [factor, fold_trigger absorbing, any_with_designated_report, ← Bool.or_assoc]
  rw [← sameBackground]
  generalize (b x0 || (pre0 ++ post0).any (triggersBefore P i t0)) = H
  generalize triggersBefore P i t0 d0 = E0
  generalize triggersBefore P i t1 d1 = E1
  cases H <;> cases E0 <;> cases E1 <;> simp_all

end TER.InformationTrigger

namespace TER.Flagship1
open InformationTrigger

private def positiveFirstReceipt (receipt : Receipt) : Bool :=
  receipt.source == .first && receipt.quantity > 0

private def receiptTrigger (M : ModelOfReality) : Bool :=
  M.privateHistory.any fun input => match input with
    | .delivered receipt => positiveFirstReceipt receipt
    | .ownSelection .. => false

private theorem receiptTrigger_update (M : ModelOfReality) (receipt : Receipt) :
    receiptTrigger (U M (.delivered receipt)) = (receiptTrigger M || positiveFirstReceipt receipt) := by
  simp [receiptTrigger, U]

private theorem secondChoice_factors (M : ModelOfReality) :
    (D .a .second M).val = if receiptTrigger M then .abstain else .request := by
  simp only [D, receiptTrigger, positiveFirstReceipt]
  split <;> simp_all <;> assumption

/-- The public schedules differ. The remembered own request and B's private receipt
leave H false in both cases. A's positive receipt is eligible only in the early schedule. -/
theorem receipt_timing_changes_selection_iff (stock : Nat) :
    (run .early stock).second.C.a ≠ (run .late stock).second.C.a ↔
      0 < P_i (run .early stock).first.Y .a := by
  let first := (run .early stock).first
  let remembered (schedule : Schedule) := U ⟨schedule, []⟩ (.ownSelection .first (first.C.at .a))
  have comparison := selection_ne_iff receiptTrigger_update secondChoice_factors (by decide) .a
    (x0 := remembered .early) (x1 := remembered .late)
    (t0 := selectionStage .early .second) (t1 := selectionStage .late .second)
    (d0 := σ .early .first .a first) (d1 := σ .late .first .a first)
    (pre0 := [σ .early .first .b first]) (post0 := [])
    (pre1 := [σ .late .first .b first]) (post1 := []) rfl
  change (run .early stock).second.C.a ≠ (run .late stock).second.C.a ↔
    false = false ∧ (decide (0 < P_i first.Y .a) ^^ false) = true at comparison
  simpa using comparison

#print axioms receiptTrigger_update
#print axioms secondChoice_factors
#print axioms receipt_timing_changes_selection_iff

end TER.Flagship1

namespace EconlibGrimTrigger
open Econlib.GameTheory EconlibExamples.GameTheory.GrimTriggerPD TER.InformationTrigger

private noncomputable def noncooperative (c : Profile) : Bool := by
  classical exact decide (c ≠ cooperativeProfile)

private noncomputable def punishmentTriggered (h : History) : Bool := by
  classical exact decide (¬ Clean h)

private theorem punishment_append (h : History) (c : Profile) :
    punishmentTriggered (h ++ [c]) = (punishmentTriggered h || noncooperative c) := by
  classical
  have clean : Clean (h ++ [c]) ↔ Clean h ∧ c = cooperativeProfile := by
    have step := List.forall_mem_append (p := fun a : Profile => a = cooperativeProfile)
      (l₁ := h) (l₂ := [c])
    rw [List.forall_mem_singleton] at step
    exact step
  simp [punishmentTriggered, noncooperative, clean]

private theorem choice_factors (i : Fin 2) (h : History) :
    (D i h).val = if punishmentTriggered h then defect else cooperate := by
  classical
  by_cases clean : Clean h
  · have selected := (selection_agrees h).trans (RepeatedGame.grimTriggerProfile_of_isClean clean)
    simpa [select, punishmentTriggered, clean, cooperativeProfile] using congrFun selected i
  · have selected := (selection_agrees h).trans (RepeatedGame.grimTriggerProfile_of_not_isClean clean)
    simpa [select, punishmentTriggered, clean, defectionProfile] using congrFun selected i

/-- Both realized profiles are publicly delivered before selection under the source monitoring rule.
A published unilateral defection changes the next choice exactly from a clean history. -/
theorem published_defection_changes_choice_iff (h : History) (i : Fin 2)
    {p0 p1 t0 t1 : Nat} (before0 : p0 < t0) (before1 : p1 < t1) :
    nextSelection h (TER.realize R cooperativeProfile ()) p0 t0 i ≠
      nextSelection h (TER.realize R (Function.update cooperativeProfile 0 defect) ()) p1 t1 i ↔
    Clean h := by
  classical
  let c := Function.update cooperativeProfile 0 defect
  have differs : c ≠ cooperativeProfile := by
    intro same
    have own := congrFun same 0
    simp [c, cooperativeProfile, cooperate, defect] at own
  let round0 := TER.realize R cooperativeProfile ()
  let round1 := TER.realize R c ()
  have comparison := selection_ne_iff (U := fun (x : History) (r : Profile) => x ++ [r])
    punishment_append (choice_factors i) (by decide) i
    (x0 := h) (x1 := h) (t0 := t0) (t1 := t1)
    (d0 := ⟨i, p0, round0.Y.1⟩) (d1 := ⟨i, p1, round1.Y.1⟩)
    (pre0 := []) (post0 := []) (pre1 := []) (post1 := []) rfl
  have folded (reports : List Profile) : reports.foldl (fun x r => x ++ [r]) h = h ++ reports := by
    simpa only [← List.flatMap_def, List.flatMap_singleton'] using
      (List.foldl_append_eq_append (l := reports) (f := fun r => [r]) (l' := h))
  simp only [List.nil_append] at comparison
  rw [folded, folded] at comparison
  simpa [nextSelection, historyAt, triggersBefore, punishmentTriggered, noncooperative,
    before0, before1, round0, round1, TER.realize, R, differs, c] using comparison

#print axioms punishment_append
#print axioms choice_factors
#print axioms published_defection_changes_choice_iff

end EconlibGrimTrigger

namespace TER.InformationTrigger
#print axioms fold_trigger
#print axioms fold_trigger_perm
#print axioms any_reportsBefore
#print axioms any_with_designated_report
#print axioms selection_ne_iff
end TER.InformationTrigger
