import Lean

namespace TER

/-- Model 5.1. Selection is deterministic given an admitted agent-side tuple of type `B`.
    The tuple may include valuation or a choice draw. -/
def DecisionProcess (B Action : Type) (Fhat : B → Action → Prop) :=
  (agentSide : B) → {action : Action // Fhat agentSide action}

theorem selection_mem {B Action : Type} {Fhat : B → Action → Prop}
    (D : DecisionProcess B Action Fhat) (agentSide : B) :
    Fhat agentSide (D agentSide).val :=
  (D agentSide).property

/-- Models 5.2–5.3, record the selected actions, realization conditions and joint result. -/
structure Settlement (Actions Conditions Result : Type) where
  C : Actions
  F : Conditions
  Y : Result

def realize {Actions Conditions Result : Type} (R : Actions → Conditions → Result)
    (C : Actions) (F : Conditions) : Settlement Actions Conditions Result :=
  ⟨C, F, R C F⟩

/-- Hold the recorded `F` fixed. Supply the original `C` for factual replay. -/
def replay {Actions Conditions Result : Type} (R : Actions → Conditions → Result)
    (record : Settlement Actions Conditions Result) (actions : Actions) : Result :=
  R actions record.F

theorem replay_factual {Actions Conditions Result : Type} (R : Actions → Conditions → Result)
    (C : Actions) (F : Conditions) : replay R (realize R C F) C = (realize R C F).Y :=
  rfl

/-- Model 5.5, a report and its delivery event. The stage is used by the
    specification to test availability. The update receives only the report. -/
structure Delivery (Agent Report : Type) where
  recipient : Agent
  stage : Nat
  report : Report

def reportsBefore {Agent Report : Type} [DecidableEq Agent]
    (deliveries : List (Delivery Agent Report)) (agent : Agent) (event : Nat) : List Report :=
  deliveries.filterMap fun delivery =>
    if delivery.recipient = agent ∧ delivery.stage < event then some delivery.report else none

theorem mem_reportsBefore {Agent Report : Type} [DecidableEq Agent]
    (deliveries : List (Delivery Agent Report)) (agent : Agent) (event : Nat) (report : Report) :
    report ∈ reportsBefore deliveries agent event ↔
      ∃ delivery ∈ deliveries,
        delivery.recipient = agent ∧ delivery.stage < event ∧ delivery.report = report := by
  simp only [reportsBefore, List.mem_filterMap]
  constructor
  · rintro ⟨delivery, member, source⟩
    split at source
    · rename_i available
      exact ⟨delivery, member, available.1, available.2, Option.some.inj source⟩
    · contradiction
  · rintro ⟨delivery, member, recipient, earlier, reported⟩
    exact ⟨delivery, member, by simp [recipient, earlier, reported]⟩

end TER
