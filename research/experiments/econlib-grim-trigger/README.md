# Econlib grim trigger and TER

This correspondence uses [TER v0.6.0](../../../theory/academic.md#5-formal-architecture)
and [Econlib's repeated Prisoner's Dilemma](https://github.com/danlyng/Econlib/blob/d7bd9477476cade1c6695c8891746048ceddc52f/EconlibExamples/GameTheory/GrimTriggerPD.lean)
at commit `d7bd9477476cade1c6695c8891746048ceddc52f`. The source fixes two simultaneous
players, perfect public monitoring, stage payoffs `(T,R,P,S) = (5,3,1,0)`,
an infinite horizon, and common discount `1/2`.

## Mapping and proofs

Each player's objective is discounted payoff maximization, and both pure actions
belong to the perceived menu. `M` includes the delivered public history, the assumed
stage game, and the opponent's assumed grim-trigger strategy. The Lean selector takes
the history as input and fixes the game and opponent strategy in `V`. For each own
action, `V` uses the opponent's prescribed action at that history and combines the
current payoff from joint `R` with Econlib's normalized infinite continuation value.
`valuation_eq_oneShot` identifies this with Econlib's value after changing just the
current action. Cooperation and defection have
values `(3,3)` after an all-cooperation history and `(1/2,1)` otherwise.
`D` compares these values. Cooperation on a tie is a rule of this model, not
part of Econlib's source; it breaks the clean-history tie in favour of the source
prescription. `selection_agrees` proves that the resulting profile equals Econlib's
prescribed profile at every history.

The fixed game supplies the objective conditions. Joint `R` records the submitted
profile and both source payoffs. Both players start with empty histories. After
realization, the completed profile is published to both players once per round,
before the next simultaneous selection. The update appends only the delivered profile.
`history_availability` and `next_selection_after_delivery` prove the information
boundary and the resulting choice. In `two_round_feedback`, cooperative play
continues after a cooperative round. A unilateral defection changes the next
profile to mutual defection once the realized profile is delivered.

`equilibrium_preserved` lifts the selector to Econlib's public strategy and
applies `grimTrigger_is_SPE`. The two-round theorem illustrates the infinite
game. The fixed stage conditions can persist, and permanent punishment follows
from the history-dependent rule. The correspondence covers the source's public
monitoring. Private or noisy monitoring would require a different source model.

## Reproduce

Run from this directory with Elan on `PATH`. The project pins Lean 4.29.0 and
uses the existing Flagship 1 TER interfaces.

```sh
lake exe cache get
lake build +EconlibExamples.GameTheory.GrimTriggerPD
lake build
lake env leanchecker --fresh EconlibGrimTrigger
```

The build prints the transitive axiom dependencies of the source equilibrium
theorem and every correspondence theorem.
