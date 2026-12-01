import TERFlagship1.Rationing

namespace TER.Flagship1

structure PeriodTrace where
  selection : Nat
  realization : Nat
  opening : Nat
  requests : Profile Nat
  grants : JointResult
  closing : Nat
  deriving Repr

structure AuditReceipt where
  recipient : Agent
  source : Period
  quantity : Nat
  ordinal : Nat
  stage : Nat
  deriving Repr

structure BenchmarkTrace where
  first : PeriodTrace
  second : PeriodTrace
  beforeFirst : Profile (List LocalInput)
  beforeSecond : Profile (List LocalInput)
  audit : List AuditReceipt
  collection : Nat
  collected : Profile Nat
  finalPrivate : Profile (List LocalInput)
  deriving Repr

def periodTrace (schedule : Schedule) (period : Period) (record : RecordedSettlement)
    (closing : ObjectiveState) : PeriodTrace :=
  ⟨selectionStage schedule period, realizationStage schedule period, record.F.stock,
    ⟨record.C.a.units, record.C.b.units⟩, record.Y, closing.stock⟩

def trace (schedule : Schedule) (openingStock : Nat) : BenchmarkTrace :=
  let history := run schedule openingStock
  let audit := ((receiptDeliveries schedule history).zipIdx 1).map fun (delivery, ordinal) =>
    ⟨delivery.recipient, delivery.report.source, delivery.report.quantity, ordinal, delivery.stage⟩
  { first := periodTrace schedule .first history.first history.afterFirst
    second := periodTrace schedule .second history.second history.afterSecond
    beforeFirst := ⟨history.beforeFirst.a.privateHistory, history.beforeFirst.b.privateHistory⟩
    beforeSecond := ⟨history.beforeSecond.a.privateHistory, history.beforeSecond.b.privateHistory⟩
    audit
    collection := collectionStage
    collected := history.afterSecond.reserved
    finalPrivate := ⟨(finalModel schedule history .a).privateHistory,
      (finalModel schedule history .b).privateHistory⟩ }

theorem trace_three_late : trace .late 3 =
    { first := ⟨1, 2, 3, ⟨1, 1⟩, ⟨1, 1⟩, 1⟩
      second := ⟨4, 5, 1, ⟨1, 1⟩, ⟨1, 0⟩, 0⟩
      beforeFirst := ⟨[], []⟩
      beforeSecond := ⟨[.ownSelection .first .request],
        [.ownSelection .first .request, .delivered ⟨.first, 1⟩]⟩
      audit := [⟨.b, .first, 1, 1, 3⟩, ⟨.a, .first, 1, 2, 6⟩,
        ⟨.a, .second, 1, 3, 7⟩, ⟨.b, .second, 0, 4, 8⟩]
      collection := 9
      collected := ⟨2, 1⟩
      finalPrivate := ⟨[.ownSelection .first .request, .ownSelection .second .request,
        .delivered ⟨.first, 1⟩, .delivered ⟨.second, 1⟩],
        [.ownSelection .first .request, .delivered ⟨.first, 1⟩,
         .ownSelection .second .request, .delivered ⟨.second, 0⟩]⟩ } := rfl

theorem trace_three_early : trace .early 3 =
    { first := ⟨1, 2, 3, ⟨1, 1⟩, ⟨1, 1⟩, 1⟩
      second := ⟨5, 6, 1, ⟨0, 1⟩, ⟨0, 1⟩, 0⟩
      beforeFirst := ⟨[], []⟩
      beforeSecond := ⟨[.ownSelection .first .request, .delivered ⟨.first, 1⟩],
        [.ownSelection .first .request, .delivered ⟨.first, 1⟩]⟩
      audit := [⟨.b, .first, 1, 1, 3⟩, ⟨.a, .first, 1, 2, 4⟩,
        ⟨.a, .second, 0, 3, 7⟩, ⟨.b, .second, 1, 4, 8⟩]
      collection := 9
      collected := ⟨1, 2⟩
      finalPrivate := ⟨[.ownSelection .first .request, .delivered ⟨.first, 1⟩,
        .ownSelection .second .abstain, .delivered ⟨.second, 0⟩],
        [.ownSelection .first .request, .delivered ⟨.first, 1⟩,
         .ownSelection .second .request, .delivered ⟨.second, 1⟩]⟩ } := rfl

theorem trace_zero_late : trace .late 0 =
    { first := ⟨1, 2, 0, ⟨1, 1⟩, ⟨0, 0⟩, 0⟩
      second := ⟨4, 5, 0, ⟨1, 1⟩, ⟨0, 0⟩, 0⟩
      beforeFirst := ⟨[], []⟩
      beforeSecond := ⟨[.ownSelection .first .request],
        [.ownSelection .first .request, .delivered ⟨.first, 0⟩]⟩
      audit := [⟨.b, .first, 0, 1, 3⟩, ⟨.a, .first, 0, 2, 6⟩,
        ⟨.a, .second, 0, 3, 7⟩, ⟨.b, .second, 0, 4, 8⟩]
      collection := 9
      collected := ⟨0, 0⟩
      finalPrivate := ⟨[.ownSelection .first .request, .ownSelection .second .request,
        .delivered ⟨.first, 0⟩, .delivered ⟨.second, 0⟩],
        [.ownSelection .first .request, .delivered ⟨.first, 0⟩,
         .ownSelection .second .request, .delivered ⟨.second, 0⟩]⟩ } := rfl

theorem trace_zero_early : trace .early 0 =
    { first := ⟨1, 2, 0, ⟨1, 1⟩, ⟨0, 0⟩, 0⟩
      second := ⟨5, 6, 0, ⟨1, 1⟩, ⟨0, 0⟩, 0⟩
      beforeFirst := ⟨[], []⟩
      beforeSecond := ⟨[.ownSelection .first .request, .delivered ⟨.first, 0⟩],
        [.ownSelection .first .request, .delivered ⟨.first, 0⟩]⟩
      audit := [⟨.b, .first, 0, 1, 3⟩, ⟨.a, .first, 0, 2, 4⟩,
        ⟨.a, .second, 0, 3, 7⟩, ⟨.b, .second, 0, 4, 8⟩]
      collection := 9
      collected := ⟨0, 0⟩
      finalPrivate := ⟨[.ownSelection .first .request, .delivered ⟨.first, 0⟩,
        .ownSelection .second .request, .delivered ⟨.second, 0⟩],
        [.ownSelection .first .request, .delivered ⟨.first, 0⟩,
         .ownSelection .second .request, .delivered ⟨.second, 0⟩]⟩ } := rfl

/-- Swapping A's post-settlement deliveries changes only audit order and A's final history. -/
theorem trace_late_reversed (openingStock : Nat) :
    let late := trace .late openingStock
    trace .lateReversed openingStock =
      { late with
        audit := [⟨.b, .first, late.first.grants.b, 1, 3⟩,
          ⟨.a, .second, late.second.grants.a, 2, 6⟩,
          ⟨.a, .first, late.first.grants.a, 3, 7⟩,
          ⟨.b, .second, late.second.grants.b, 4, 8⟩]
        finalPrivate := { late.finalPrivate with
          a := [.ownSelection .first .request, .ownSelection .second .request,
            .delivered ⟨.second, late.second.grants.a⟩,
            .delivered ⟨.first, late.first.grants.a⟩] } } := rfl

theorem one_unit_individually_fillable (F : ObjectiveConditions) (one : F.stock = 1) :
    R ⟨.request, .abstain⟩ F = ⟨1, 0⟩ ∧ R ⟨.abstain, .request⟩ F = ⟨0, 1⟩ := by
  obtain ⟨stock, ⟨⟩⟩ := F
  change stock = 1 at one
  subst stock
  exact ⟨rfl, rfl⟩

theorem one_unit_cannot_fill_both (C : SelectedActions) (F : ObjectiveConditions)
    (one : F.stock = 1) (grants : JointResult) (admissible : K C F grants) :
    ¬ (grants.a = 1 ∧ grants.b = 1) := by
  have bound := admissible.2.2.1
  unfold P_sys at bound
  omega

theorem late_second_settlement_replay :
    let factual := (run .late 3).second
    factual.F = ⟨1, .aBeforeB⟩ ∧ factual.C = ⟨.request, .request⟩ ∧
      replay R factual factual.C = factual.Y ∧ factual.Y = ⟨1, 0⟩ ∧
      replay R factual { factual.C with a := .abstain } = ⟨0, 1⟩ :=
  ⟨rfl, rfl, replay_factual _ _ _, rfl, rfl⟩

end TER.Flagship1
