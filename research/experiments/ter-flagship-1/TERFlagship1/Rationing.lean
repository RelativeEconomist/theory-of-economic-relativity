import TERFlagship1.TER

namespace TER.Flagship1

inductive Agent where
  | a | b
  deriving DecidableEq, Repr

inductive Period where
  | first | second
  deriving DecidableEq, Repr

inductive Action where
  | abstain | request
  deriving DecidableEq, Repr

def Action.units : Action → Nat
  | .abstain => 0
  | .request => 1

structure Profile (Value : Type) where
  a : Value
  b : Value
  deriving DecidableEq, Repr

def Profile.at {Value : Type} (profile : Profile Value) : Agent → Value
  | .a => profile.a
  | .b => profile.b

abbrev SelectedActions := Profile Action
abbrev JointResult := Profile Nat

inductive Priority where
  | aBeforeB
  deriving DecidableEq, Repr

/-- The objective feasible state of reality, including the fixed institution. -/
structure ObjectiveConditions where
  stock : Nat
  priority : Priority
  deriving DecidableEq, Repr

structure ObjectiveState where
  stock : Nat
  reserved : Profile Nat
  deriving DecidableEq, Repr

def P_i (Y : JointResult) (agent : Agent) : Nat := Y.at agent

def P_sys (Y : JointResult) : Nat := Y.a + Y.b

/-- One joint realization. Both requests are fixed before either grant is made. -/
def R (C : SelectedActions) (F : ObjectiveConditions) : JointResult :=
  match F.priority with
  | .aBeforeB =>
    let grantA := min C.a.units F.stock
    ⟨grantA, min C.b.units (F.stock - grantA)⟩

/-- Outcome constraints for all admitted inputs, including fixed-state replay. -/
def K (C : SelectedActions) (F : ObjectiveConditions) (Y : JointResult) : Prop :=
  Y.a ≤ C.a.units ∧ Y.b ≤ C.b.units ∧ P_sys Y ≤ F.stock ∧
  P_sys Y = min F.stock (C.a.units + C.b.units) ∧ (0 < Y.b → Y.a = C.a.units)

theorem joint_realization_satisfies_K (C : SelectedActions) (F : ObjectiveConditions) :
    K C F (R C F) := by
  rcases F with ⟨stock, ⟨⟩⟩
  simp only [K, R, P_sys]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> omega

theorem request_bound (action : Action) : action.units ≤ 1 := by
  cases action <;> decide

def ρ (S : ObjectiveState) : ObjectiveConditions := ⟨S.stock, .aBeforeB⟩

/-- Realized reservations reduce the stock available for the next realization. -/
def T (S : ObjectiveState) (F : ObjectiveConditions) (Y : JointResult) : ObjectiveState :=
  ⟨F.stock - P_sys Y, ⟨S.reserved.a + Y.a, S.reserved.b + Y.b⟩⟩

theorem stock_conservation (S : ObjectiveState) (C : SelectedActions) :
    let F := ρ S
    let Y := R C F
    F.stock = P_sys Y + (T S F Y).stock := by
  have bound := (joint_realization_satisfies_K C (ρ S)).2.2.1
  simp only [T]
  omega

/-- Model 5.4 for one continuation interval ending after the reservation.
    A fixed profile and an unchanged objective state permit zero new reservations. -/
def CanContinue (S : ObjectiveState) (C : SelectedActions) : Prop :=
  min S.stock (C.a.units + C.b.units) = 0

theorem persistence_requires_feasible_continuation (S : ObjectiveState) (C : SelectedActions)
    (infeasible : ¬ CanContinue S C) : T S (ρ S) (R C (ρ S)) ≠ S := by
  intro unchanged
  have stockUnchanged := congrArg ObjectiveState.stock unchanged
  have conservation := stock_conservation S C
  have fulfilled := (joint_realization_satisfies_K C (ρ S)).2.2.2.1
  change (T S (ρ S) (R C (ρ S))).stock = S.stock at stockUnchanged
  change S.stock = P_sys (R C (ρ S)) + (T S (ρ S) (R C (ρ S))).stock at conservation
  rw [stockUnchanged] at conservation
  have noGrant : P_sys (R C (ρ S)) = 0 := by omega
  exact infeasible (fulfilled.symm.trans noGrant)

inductive Schedule where
  | late | early | lateReversed
  deriving DecidableEq, Repr

def selectionStage (schedule : Schedule) (period : Period) : Nat :=
  match period, schedule with
  | .first, _ => 1
  | .second, .late => 4
  | .second, .early => 5
  | .second, .lateReversed => 4

def realizationStage (schedule : Schedule) (period : Period) : Nat :=
  match period, schedule with
  | .first, _ => 2
  | .second, .late => 5
  | .second, .early => 6
  | .second, .lateReversed => 5

def deliveryStage (schedule : Schedule) (period : Period) (agent : Agent) : Nat :=
  match period, agent, schedule with
  | .first, .b, _ => 3
  | .first, .a, .late => 6
  | .first, .a, .early => 4
  | .first, .a, .lateReversed => 7
  | .second, .a, .lateReversed => 6
  | .second, .a, _ => 7
  | .second, .b, _ => 8

def collectionStage : Nat := 9

theorem selection_precedes_realization (schedule : Schedule) (period : Period) :
    selectionStage schedule period < realizationStage schedule period := by
  cases schedule <;> cases period <;> decide

structure Receipt where
  source : Period
  quantity : Nat
  deriving DecidableEq, Repr

inductive LocalInput where
  | ownSelection (period : Period) (action : Action)
  | delivered (receipt : Receipt)
  deriving DecidableEq, Repr

structure ModelOfReality where
  publicSchedule : Schedule
  privateHistory : List LocalInput
  deriving DecidableEq, Repr

/-- The perceived feasible set contains both attempts at both selections. -/
def Fhat (_M : ModelOfReality) (action : Action) : Prop :=
  action = .abstain ∨ action = .request

def D (agent : Agent) (period : Period) : DecisionProcess ModelOfReality Action Fhat :=
  fun M =>
    match agent, period with
    | .a, .second =>
      if M.privateHistory.any (fun input => match input with
          | .delivered receipt => receipt.source == .first && receipt.quantity > 0
          | .ownSelection .. => false) then
        ⟨.abstain, Or.inl rfl⟩
      else
        ⟨.request, Or.inr rfl⟩
    | _, _ => ⟨.request, Or.inr rfl⟩

def select (period : Period) (models : Profile ModelOfReality) : SelectedActions :=
  ⟨(D .a period models.a).val, (D .b period models.b).val⟩

theorem selected_from_Fhat (period : Period) (models : Profile ModelOfReality) (agent : Agent) :
    Fhat (models.at agent) ((select period models).at agent) := by
  cases agent
  · exact selection_mem (D .a period) models.a
  · exact selection_mem (D .b period) models.b

abbrev RecordedSettlement := Settlement SelectedActions ObjectiveConditions JointResult
abbrev ReceiptDelivery := Delivery Agent Receipt

/-- The observation rule σ reports only the recipient's realized reservation. -/
def σ (schedule : Schedule) (period : Period) (agent : Agent)
    (settlement : RecordedSettlement) : ReceiptDelivery :=
  ⟨agent, deliveryStage schedule period agent, ⟨period, P_i settlement.Y agent⟩⟩

def U (M : ModelOfReality) (information : LocalInput) : ModelOfReality :=
  { M with privateHistory := M.privateHistory ++ [information] }

/-- At the second selection the available information consists of own choice 1 and
    first-settlement reports already delivered to this agent. -/
def beforeSecondSelection (schedule : Schedule) (first : RecordedSettlement)
    (agent : Agent) : ModelOfReality :=
  let firstDeliveries := [σ schedule .first .b first, σ schedule .first .a first]
  let available := reportsBefore firstDeliveries agent (selectionStage schedule .second)
  let remembered := U ⟨schedule, []⟩ (.ownSelection .first (first.C.at agent))
  available.foldl (fun M receipt => U M (.delivered receipt)) remembered

structure Run where
  beforeFirst : Profile ModelOfReality
  first : RecordedSettlement
  afterFirst : ObjectiveState
  beforeSecond : Profile ModelOfReality
  second : RecordedSettlement
  afterSecond : ObjectiveState

/-- Two compositions of Models 5.1, 5.3 and 5.5. Stock can vary for the general
    proofs. The four benchmark traces use the opening stocks 0 and 3. -/
def run (schedule : Schedule) (openingStock : Nat) : Run :=
  let initial : ObjectiveState := ⟨openingStock, ⟨0, 0⟩⟩
  let beforeFirst : Profile ModelOfReality := ⟨⟨schedule, []⟩, ⟨schedule, []⟩⟩
  let first := realize R (select .first beforeFirst) (ρ initial)
  let afterFirst := T initial first.F first.Y
  let beforeSecond : Profile ModelOfReality :=
    ⟨beforeSecondSelection schedule first .a, beforeSecondSelection schedule first .b⟩
  let second := realize R (select .second beforeSecond) (ρ afterFirst)
  let afterSecond := T afterFirst second.F second.Y
  ⟨beforeFirst, first, afterFirst, beforeSecond, second, afterSecond⟩

def Run.settlement (history : Run) : Period → RecordedSettlement
  | .first => history.first
  | .second => history.second

def Run.models (history : Run) : Period → Profile ModelOfReality
  | .first => history.beforeFirst
  | .second => history.beforeSecond

private def insertDelivery (delivery : ReceiptDelivery)
    (ordered : List ReceiptDelivery) : List ReceiptDelivery :=
  let earlier := ordered.takeWhile (fun candidate => decide (candidate.stage < delivery.stage))
  ordered.insertIdx earlier.length delivery

private theorem mem_insertDelivery (entry delivery : ReceiptDelivery)
    (ordered : List ReceiptDelivery) :
    entry ∈ insertDelivery delivery ordered ↔ entry = delivery ∨ entry ∈ ordered :=
  List.mem_insertIdx (List.takeWhile_sublist _).length_le

/-- Declared delivery order shared by private updates and the audit. -/
def receiptDeliveries (schedule : Schedule) (history : Run) : List ReceiptDelivery :=
  [σ schedule .first .b history.first, σ schedule .first .a history.first,
   σ schedule .second .a history.second, σ schedule .second .b history.second].foldr
    insertDelivery []

def finalModel (schedule : Schedule) (history : Run) (agent : Agent) : ModelOfReality :=
  let laterDeliveries := (receiptDeliveries schedule history).filter fun delivery =>
    decide (selectionStage schedule .second < delivery.stage)
  let available := reportsBefore laterDeliveries agent collectionStage
  let remembered := U (history.beforeSecond.at agent)
    (.ownSelection .second (history.second.C.at agent))
  available.foldl (fun M receipt => U M (.delivered receipt)) remembered

theorem run_allocation_constraints (schedule : Schedule) (openingStock : Nat) (period : Period) :
    let settlement := (run schedule openingStock).settlement period
    K settlement.C settlement.F settlement.Y := by
  cases period
  · exact joint_realization_satisfies_K _ _
  · exact joint_realization_satisfies_K _ _

theorem stock_carries_over (schedule : Schedule) (openingStock : Nat) :
    let history := run schedule openingStock
    history.second.F.stock = history.afterFirst.stock := rfl

theorem run_stock_conservation (schedule : Schedule) (openingStock : Nat) :
    let history := run schedule openingStock
    openingStock = P_sys history.first.Y + history.afterFirst.stock ∧
      history.second.F.stock = P_sys history.second.Y + history.afterSecond.stock ∧
      openingStock = P_sys history.afterSecond.reserved + history.afterSecond.stock := by
  have first := stock_conservation ⟨openingStock, ⟨0, 0⟩⟩
    (run schedule openingStock).first.C
  have second := stock_conservation (run schedule openingStock).afterFirst
    (run schedule openingStock).second.C
  change openingStock = P_sys (run schedule openingStock).first.Y +
    (run schedule openingStock).afterFirst.stock at first
  change (run schedule openingStock).second.F.stock = P_sys (run schedule openingStock).second.Y +
    (run schedule openingStock).afterSecond.stock at second
  refine ⟨first, second, ?_⟩
  have carry := stock_carries_over schedule openingStock
  change (run schedule openingStock).second.F.stock = (run schedule openingStock).afterFirst.stock
    at carry
  have reserved : P_sys (run schedule openingStock).afterSecond.reserved =
      P_sys (run schedule openingStock).first.Y + P_sys (run schedule openingStock).second.Y := by
    simp only [P_sys, run, T, Nat.zero_add]
    omega
  omega

theorem deliveries_causal_and_truthful (schedule : Schedule) (openingStock : Nat)
    (delivery : ReceiptDelivery) (member : delivery ∈ receiptDeliveries schedule (run schedule openingStock)) :
    let history := run schedule openingStock
    realizationStage schedule delivery.report.source < delivery.stage ∧
      delivery.report.quantity = P_i (history.settlement delivery.report.source).Y delivery.recipient := by
  simp only [receiptDeliveries, List.foldr_cons, List.foldr_nil, mem_insertDelivery,
    List.not_mem_nil, or_false] at member
  rcases member with rfl | rfl | rfl | rfl <;> cases schedule <;>
    exact ⟨by simp only [σ, realizationStage, deliveryStage]; decide, rfl⟩

theorem preselection_reports_match_delivery_prefix (schedule : Schedule) (openingStock : Nat)
    (period : Period) (agent : Agent) :
    let history := run schedule openingStock
    ((history.models period).at agent).privateHistory.filterMap (fun input => match input with
      | .delivered receipt => some receipt
      | .ownSelection .. => none) =
      reportsBefore (receiptDeliveries schedule history) agent (selectionStage schedule period) := by
  cases schedule <;> cases period <;> cases agent <;> rfl

theorem preselection_private_inputs (schedule : Schedule) (openingStock : Nat) :
    let history := run schedule openingStock
    history.beforeFirst.a.privateHistory = [] ∧ history.beforeFirst.b.privateHistory = [] ∧
      history.beforeSecond.a.privateHistory =
        [.ownSelection .first .request] ++ (match schedule with
          | .late => []
          | .early => [.delivered ⟨.first, P_i history.first.Y .a⟩]
          | .lateReversed => []) ∧
      history.beforeSecond.b.privateHistory =
        [.ownSelection .first .request, .delivered ⟨.first, P_i history.first.Y .b⟩] := by
  cases schedule <;> exact ⟨rfl, rfl, rfl, rfl⟩

theorem selection_consistent_at_fixed_agent_inputs (schedule schedule' : Schedule)
    (openingStock openingStock' : Nat) (agent : Agent)
    (sameInputs : (run schedule openingStock).beforeSecond.at agent =
      (run schedule' openingStock').beforeSecond.at agent) :
    (run schedule openingStock).second.C.at agent = (run schedule' openingStock').second.C.at agent := by
  cases agent
  · exact congrArg (fun M => (D .a .second M).val) sameInputs
  · exact congrArg (fun M => (D .b .second M).val) sameInputs

theorem late_receipt_cannot_change_A_second_selection (openingStock openingStock' : Nat) :
    (run .late openingStock).beforeSecond.a = (run .late openingStock').beforeSecond.a ∧
      (run .late openingStock).second.C.a = (run .late openingStock').second.C.a :=
  ⟨rfl, rfl⟩

end TER.Flagship1
