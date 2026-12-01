import TERFlagship1
import IndependentArch

namespace Checkpoint5

structure SharedTrace where
  stages : List Nat
  rows : List (List Nat)
  audit : List (List Nat)
  beforeFirst : List (List (List Nat))
  beforeSecond : List (List (List Nat))
  finalPrivate : List (List (List Nat))
  collected : List Nat
  deriving DecidableEq, Repr

structure SharedReplay where
  settlementStage : Nat
  opening : Nat
  priority : List Nat
  requests : List Nat
  recordedGrants : List Nat
  factualRerun : List Nat
  amendedOpening : Nat
  amendedRequests : List Nat
  amendedGrants : List Nat
  deriving DecidableEq, Repr

def frozen : List SharedTrace :=
  [⟨[1,2,4,5,9], [[3,1,1,1,1,1],[1,1,1,1,0,0]], [[1,1,1,1,3],[0,1,1,2,6],[0,2,1,3,7],[1,2,0,4,8]], [[],[]], [[[0,1,1]],[[0,1,1],[1,1,1]]], [[[0,1,1],[0,2,1],[1,1,1],[1,2,1]],[[0,1,1],[1,1,1],[0,2,1],[1,2,0]]], [2,1]⟩,
   ⟨[1,2,5,6,9], [[3,1,1,1,1,1],[1,0,1,0,1,0]], [[1,1,1,1,3],[0,1,1,2,4],[0,2,0,3,7],[1,2,1,4,8]], [[],[]], [[[0,1,1],[1,1,1]],[[0,1,1],[1,1,1]]], [[[0,1,1],[1,1,1],[0,2,0],[1,2,0]],[[0,1,1],[1,1,1],[0,2,1],[1,2,1]]], [1,2]⟩,
   ⟨[1,2,4,5,9], [[0,1,1,0,0,0],[0,1,1,0,0,0]], [[1,1,0,1,3],[0,1,0,2,6],[0,2,0,3,7],[1,2,0,4,8]], [[],[]], [[[0,1,1]],[[0,1,1],[1,1,0]]], [[[0,1,1],[0,2,1],[1,1,0],[1,2,0]],[[0,1,1],[1,1,0],[0,2,1],[1,2,0]]], [0,0]⟩,
   ⟨[1,2,5,6,9], [[0,1,1,0,0,0],[0,1,1,0,0,0]], [[1,1,0,1,3],[0,1,0,2,4],[0,2,0,3,7],[1,2,0,4,8]], [[],[]], [[[0,1,1],[1,1,0]],[[0,1,1],[1,1,0]]], [[[0,1,1],[1,1,0],[0,2,1],[1,2,0]],[[0,1,1],[1,1,0],[0,2,1],[1,2,0]]], [0,0]⟩]

def frozenReplay : SharedReplay :=
  ⟨5, 1, [0,1], [1,1], [1,0], [1,0], 1, [0,1], [0,1]⟩
open IndependentArch.Schedule
open IndependentArch.Benchmark

def iaAgent : Requester → Nat | .A => 0 | .B => 1

def iaObs : Obs → List Nat
  | .ownReq t q => [0,t,q]
  | .rcpt t q => [1,t,q]

def iaHistory (hist : Requester → List Obs) : List (List (List Nat)) :=
  [hist .A |>.map iaObs, hist .B |>.map iaObs]

def iaStage (S : List (Event Requester)) (event : Event Requester) : Nat :=
  S.findIdx (fun e => decide (e = event)) + 1

def iaTrace (S : List (Event Requester)) (stock : Nat) : SharedTrace :=
  let c := run model stock S
  let audit := c.audit.map fun r => [iaAgent r.recipient,r.source,r.qty,r.ord,r.stage]
  let row := fun t => [c.openS t,c.req t .A,c.req t .B,c.grant t .A,c.grant t .B,c.closeS t]
  ⟨[iaStage S (.lock 1),iaStage S (.settle 1),iaStage S (.lock 2),
      iaStage S (.settle 2),iaStage S .collect], [row 1,row 2], audit,
    iaHistory (preLockHist model stock S 1), iaHistory (preLockHist model stock S 2),
    iaHistory c.hist,[c.collected .A,c.collected .B]⟩

def iaReplay : SharedReplay :=
  let c := runL model 3 (S_LATE.take 4)
  let factual := step model c (.settle 2)
  let amended := { c with req := upd c.req 2 (upd (c.req 2) .A 0) }
  let grant := step model amended (.settle 2)
  let recorded := run model 3 S_LATE
  ⟨iaStage S_LATE (.settle 2),c.stock,model.π.map iaAgent,[c.req 2 .A,c.req 2 .B],
    [recorded.grant 2 .A,recorded.grant 2 .B],[factual.grant 2 .A,factual.grant 2 .B],
    amended.stock,[amended.req 2 .A,amended.req 2 .B],[grant.grant 2 .A,grant.grant 2 .B]⟩

section
open TER.Flagship1

def terAgent : Agent → Nat | .a => 0 | .b => 1

def terPeriod : Period → Nat | .first => 1 | .second => 2

def terObs : LocalInput → List Nat
  | .ownSelection t a => [0,terPeriod t,a.units]
  | .delivered r => [1,terPeriod r.source,r.quantity]

def terHistory (p : Profile (List LocalInput)) : List (List (List Nat)) :=
  [p.a.map terObs,p.b.map terObs]

def terRow (t : PeriodTrace) : List Nat :=
  [t.opening,t.requests.a,t.requests.b,t.grants.a,t.grants.b,t.closing]

def terTrace (s : Schedule) (stock : Nat) : SharedTrace :=
  let t := trace s stock
  ⟨[t.first.selection,t.first.realization,t.second.selection,t.second.realization,t.collection],
    [terRow t.first,terRow t.second],
    t.audit.map (fun r => [terAgent r.recipient,terPeriod r.source,r.quantity,r.ordinal,r.stage]),
    terHistory t.beforeFirst, terHistory t.beforeSecond, terHistory t.finalPrivate,
    [t.collected.a,t.collected.b]⟩

def terReplay : SharedReplay :=
  let c := (TER.Flagship1.run .late 3).second
  let factual := TER.replay R c c.C
  let amended := { c.C with a := .abstain }
  let grant := TER.replay R c amended
  let priority := match c.F.priority with | .aBeforeB => [0,1]
  ⟨realizationStage .late .second,c.F.stock,priority,[c.C.a.units,c.C.b.units],
    [c.Y.a,c.Y.b],[factual.a,factual.b],c.F.stock,
    [amended.a.units,amended.b.units],[grant.a,grant.b]⟩
end

theorem competitor_exact : [iaTrace S_LATE 3,iaTrace S_EARLY 3,iaTrace S_LATE 0,
    iaTrace S_EARLY 0] = frozen := by decide

theorem ter_exact : [terTrace .late 3,terTrace .early 3,terTrace .late 0,
    terTrace .early 0] = frozen := by decide

theorem competitor_replay_exact : iaReplay = frozenReplay := by decide

theorem ter_replay_exact : terReplay = frozenReplay := by decide

#print axioms competitor_exact
#print axioms ter_exact
#print axioms competitor_replay_exact
#print axioms ter_replay_exact

end Checkpoint5
