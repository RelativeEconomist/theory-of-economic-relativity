import EconlibExamples.GameTheory.GrimTriggerPD
import TERFlagship1.TER

namespace EconlibGrimTrigger

open Econlib.GameTheory EconlibExamples.GameTheory.GrimTriggerPD

abbrev Profile := Fin 2 → Fin 2
abbrev History := List Profile
abbrev Clean := repeatedPD.IsClean cooperativeProfile

noncomputable def prescribed (h : History) : Profile :=
  fun i => repeatedPD.grimTrigger cooperativeProfile defectionProfile i h

def R (c : Profile) (_ : Unit) : Profile × (Fin 2 → ℝ) :=
  (c, fun i => pd.payoff i c)

abbrev Round := TER.Settlement Profile Unit (Profile × (Fin 2 → ℝ))

theorem realization_eq_stage (c : Profile) :
    (TER.realize R c ()).Y = (c, fun i => pd.payoff i c) := rfl

private noncomputable def oneShotProfile (i : Fin 2) (h : History) (a : Fin 2)
    (k : History) : Profile := by
  classical
  exact if k = h then Function.update (prescribed h) i a else prescribed k

/-- Change one current action, with the source strategy at every other decision. -/
noncomputable def oneShot (i : Fin 2) (h : History) (a : Fin 2) : repeatedPD.PublicStrategy :=
  repeatedPD.pureStrategy (fun j k => oneShotProfile i h a k j)

/-- Normalized value of this round and its infinite continuation under grim trigger. -/
noncomputable def V (i : Fin 2) (h : History) (a : Fin 2) : ℝ :=
  let y := R (Function.update (prescribed h) i a) ()
  (1 - repeatedPD.discount) * y.2 i +
    repeatedPD.discount * repeatedPD.continuationValue grimTrigger (h ++ [y.1]) i

theorem valuation_eq_oneShot (i : Fin 2) (h : History) (a : Fin 2) :
    V i h a = repeatedPD.continuationValue (oneShot i h a) h i := by
  classical
  change repeatedPD.stage.PublicHistory at h
  have nextValue (c : repeatedPD.stage.ActionProfile) :
      repeatedPD.continuationValue (oneShot i h a) (h ++ [c]) i =
        repeatedPD.continuationValue grimTrigger (h ++ [c]) i := by
    refine repeatedPD.continuationValue_congr (h ++ [c]) i (fun j suffix => ?_)
    apply repeatedPD.pureStrategy_apply_eq_of_apply_eq
    let extended : History := h ++ [c] ++ suffix
    have later : extended ≠ (h : History) := by
      intro eq
      change h ++ [c] ++ suffix = h at eq
      have lengths := congrArg List.length eq
      simp only [List.length_append, List.length_singleton] at lengths
      omega
    have agrees : oneShotProfile i h a extended = prescribed extended := by
      unfold oneShotProfile
      split
      · rename_i equal
        exact (later equal).elim
      · rfl
    exact congrFun agrees j
  have currentProfile :
      (fun j => oneShotProfile i h a h j) = Function.update (prescribed h) i a := by
    simp [oneShotProfile]
  rw [repeatedPD.continuationValue_eq_step, repeatedPD.stagePayoff_eq_sum_stageProfileProb]
  simp only [nextValue]
  simp [oneShot, repeatedPD.stageProfileProb_pureStrategy, currentProfile, ite_mul]
  rfl

private theorem clean_append (h : History) (c : Profile) :
    Clean (h ++ [c]) ↔ Clean h ∧ c = cooperativeProfile := by
  refine ⟨fun clean => ⟨?_, ?_⟩, ?_⟩
  · intro a member
    exact clean a (List.mem_append.mpr (Or.inl member))
  · exact clean c (List.mem_append.mpr (Or.inr (List.mem_singleton.mpr rfl)))
  · rintro ⟨clean, same⟩ a member
    rcases List.mem_append.mp member with member | member
    · exact clean a member
    · exact (List.mem_singleton.mp member).trans same

theorem valuation_clean (i : Fin 2) {h : History} (clean : Clean h) :
    V i h cooperate = 3 ∧ V i h defect = 3 := by
  have profile : prescribed h = cooperativeProfile :=
    RepeatedGame.grimTriggerProfile_of_isClean clean
  have unchanged : Function.update cooperativeProfile i cooperate = cooperativeProfile :=
    Function.update_eq_self i cooperativeProfile
  have changed : ¬ Clean (h ++ [Function.update cooperativeProfile i defect]) := by
    intro stillClean
    have action := congrFun ((clean_append _ _).mp stillClean).2 i
    simp [cooperativeProfile, cooperate, defect] at action
  constructor
  · rw [V, profile, unchanged]
    change (1 - repeatedPD.discount) * pd.payoff i cooperativeProfile +
      repeatedPD.discount * repeatedPD.continuationValue grimTrigger (h ++ [cooperativeProfile]) i = 3
    have continuation : repeatedPD.continuationValue grimTrigger (h ++ [cooperativeProfile]) i = 3 :=
      continuationValue_grimTrigger_clean (RepeatedGame.isClean_append clean) i
    rw [continuation]
    fin_cases i <;> norm_num [repeatedPD, pd, cooperativeProfile, cooperate]
  · rw [V, profile]
    simp only [R, continuationValue_grimTrigger_dirty changed]
    fin_cases i <;> norm_num [repeatedPD, pd, cooperativeProfile, cooperate, defect, Function.update]

theorem valuation_dirty (i : Fin 2) {h : History} (dirty : ¬ Clean h) :
    V i h cooperate = 1 / 2 ∧ V i h defect = 1 := by
  have profile : prescribed h = defectionProfile :=
    RepeatedGame.grimTriggerProfile_of_not_isClean dirty
  have continuation (c : Profile) : repeatedPD.continuationValue grimTrigger (h ++ [c]) i = 1 :=
    continuationValue_grimTrigger_dirty (RepeatedGame.not_isClean_append dirty c) i
  constructor <;> rw [V, profile]
  all_goals
    simp only [R]
    rw [continuation]
    fin_cases i <;> norm_num [repeatedPD, pd, defectionProfile, cooperate, defect, Function.update]

def Fhat (_ : History) (_ : Fin 2) : Prop := True

/-- At the source discount factor, cooperation wins the clean-history tie. -/
noncomputable def D (i : Fin 2) : TER.DecisionProcess History (Fin 2) Fhat := fun h =>
  ⟨if V i h defect ≤ V i h cooperate then cooperate else defect, trivial⟩

noncomputable def select (h : History) : Profile := fun i => (D i h).val

theorem selection_agrees (h : History) : select h = prescribed h := by
  funext i
  change (D i h).val = repeatedPD.grimTrigger cooperativeProfile defectionProfile i h
  by_cases clean : Clean h
  · rcases valuation_clean i clean with ⟨cooperation, defection⟩
    rw [RepeatedGame.grimTrigger_of_isClean clean]
    simp [D, cooperation, defection, cooperativeProfile]
  · rcases valuation_dirty i clean with ⟨cooperation, defection⟩
    rw [RepeatedGame.grimTrigger_of_not_isClean clean]
    norm_num [D, cooperation, defection, defectionProfile]

/-- The public broadcast gives both players the same completed profile. -/
def historyAt (h : History) (round : Round) (publication decision : Nat) (i : Fin 2) : History :=
  h ++ TER.reportsBefore [⟨i, publication, round.Y.1⟩] i decision

theorem history_availability (h : History) (round : Round) (publication decision : Nat) (i : Fin 2) :
    historyAt h round publication decision i =
      if publication < decision then h ++ [round.Y.1] else h := by
  by_cases earlier : publication < decision <;> simp [historyAt, TER.reportsBefore, earlier]

noncomputable def nextSelection (h : History) (round : Round) (publication decision : Nat) : Profile :=
  fun i => (D i (historyAt h round publication decision i)).val

open scoped Classical in
theorem next_selection_after_delivery (h : History) (c : Profile) {publication decision : Nat}
    (earlier : publication < decision) :
    nextSelection h (TER.realize R c ()) publication decision =
      if Clean h ∧ c = cooperativeProfile then cooperativeProfile else defectionProfile := by
  classical
  have next : nextSelection h (TER.realize R c ()) publication decision = select (h ++ [c]) := by
    funext i
    change (D i (historyAt h (TER.realize R c ()) publication decision i)).val =
      (D i (h ++ [c])).val
    rw [history_availability, if_pos earlier]
    rfl
  rw [next, selection_agrees]
  by_cases clean : Clean h ∧ c = cooperativeProfile
  · rw [if_pos clean]
    exact RepeatedGame.grimTriggerProfile_of_isClean ((clean_append h c).mpr clean)
  · rw [if_neg clean]
    exact RepeatedGame.grimTriggerProfile_of_not_isClean (fun hc => clean ((clean_append h c).mp hc))

/-- The first two rounds of the infinite game, with a fixed-state unilateral deviation. -/
theorem two_round_feedback :
    let first := select []
    let factual := TER.realize R first ()
    let deviating := TER.realize R (Function.update first 0 defect) factual.F
    first = cooperativeProfile ∧
      nextSelection [] factual 1 2 = cooperativeProfile ∧
      nextSelection [] deviating 1 1 = cooperativeProfile ∧
      nextSelection [] deviating 1 2 = defectionProfile := by
  classical
  have first : select [] = cooperativeProfile := by
    rw [selection_agrees]
    exact RepeatedGame.grimTriggerProfile_of_isClean (repeatedPD.isClean_nil cooperativeProfile)
  have changed : Function.update cooperativeProfile (0 : Fin 2) defect ≠ cooperativeProfile := by
    intro eq
    have action := congrFun eq 0
    simp [cooperativeProfile, cooperate, defect] at action
  refine ⟨first, ?_, ?_, ?_⟩
  · rw [first, next_selection_after_delivery [] _ (by decide)]
    exact if_pos ⟨repeatedPD.isClean_nil _, rfl⟩
  · funext i
    change (D i (historyAt [] _ 1 1 i)).val = cooperativeProfile i
    rw [history_availability, if_neg (by decide)]
    exact congrFun first i
  · change nextSelection [] (TER.realize R (Function.update (select []) 0 defect) ()) 1 2 = _
    rw [first, next_selection_after_delivery [] _ (by decide)]
    exact if_neg (fun clean => changed clean.2)

theorem equilibrium_preserved :
    repeatedPD.IsSubgamePerfectEquilibrium (repeatedPD.pureStrategy (fun i h => (D i h).val)) := by
  have rule : (fun i h => (D i h).val) = (fun i h => prescribed h i) := by
    funext i h
    exact congrFun (selection_agrees h) i
  exact (congrArg (fun choose => repeatedPD.IsSubgamePerfectEquilibrium
    (repeatedPD.pureStrategy choose)) rule).mpr grimTrigger_is_SPE

#print axioms grimTrigger_is_SPE
#print axioms realization_eq_stage
#print axioms valuation_eq_oneShot
#print axioms clean_append
#print axioms valuation_clean
#print axioms valuation_dirty
#print axioms selection_agrees
#print axioms history_availability
#print axioms next_selection_after_delivery
#print axioms two_round_feedback
#print axioms equilibrium_preserved

end EconlibGrimTrigger
