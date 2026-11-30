# Econlib matching pennies ↔ TER §§5.1, 5.3, 5.7

A minimal correspondence between Econlib's verified matching-pennies equilibrium theorems
and TER v0.6.0, with TER's interfaces unchanged.

## Sources

- Econlib `d7bd9477476cade1c6695c8891746048ceddc52f`,
  `EconlibExamples/GameTheory/MatchingPennies.lean`. The file reuses
  `matchingPennies_uniform_is_mixed_nash`, `matchingPennies_mixed_nash_unique`,
  `isMixedNash_iff`, `expectedPayoff_eq_sum` and the closed forms `expectedPayoff_p0/p1_closed`.
- TER: `../ter-flagship-1/TERFlagship1/TER.lean`, compiled in place (`DecisionProcess`, `realize`).

## Mapping

| TER | Here |
|---|---|
| `F̂_i` | heads and tails (`Fhat` is everywhere true) |
| `u^D_i`, `D_i` | an action-valued draw; `D` returns it, so `C_i` is the pure action |
| mixed strategy `σ_i` | the declared law of the draw, hence of `D_i` |
| `M_i` | candidate belief `β_i` about the opponent's mixed strategy |
| `V_i` | expected `R` payoff of a pure action under `β_i`; `EV` extends it to mixed strategies |
| joint `R`, `F` | Econlib's pure payoffs; `F = ()` (fixed game) |
| §5.7 | candidates `(σ, β)`; conditions `BeliefConsistent` and `Optimal` (all mixed deviations) |

## Verified results

| Theorem | Statement |
|---|---|
| `selection_law` | The draw law pushed through `D_i` is `σ_i` (finite sum). |
| `expected_settlement` | Under independent draws, expected `R` payoff of the joint selection = Econlib's `expectedPayoff`. |
| `EV_eq_expectedPayoff` | `EV_i(q; β)` = Econlib's expected payoff when `i` plays `q` and the opponent plays `β`. |
| `EV_consistent` | With consistent belief, `EV_i(q; σ_{-i})` = Econlib's payoff after `i` alone deviates to `q`. |
| `equilibrium_iff_uniform` | Belief consistency ∧ optimality ⟺ `σ` uniform and both beliefs uniform. |

All depend only on `propext`, `Classical.choice`, `Quot.sound`. `leanchecker --fresh` replays
the whole import closure (exit 0, about 21 minutes).

`equilibrium_iff_uniform` rests on the valuation `EV` and the expected-payoff bridge
(`EV_consistent`, via `EV_eq_expectedPayoff`) together with Econlib's Nash theorems. It does not
use `selection_law` or `expected_settlement`, which separately connect the declared draw law and
the joint `R` settlement to Econlib's expected payoff.

## Scope and limits

This proves the **equilibrium conditions**, not stochastic selection. No draw is executed or
sampled. The draw's law is declared, and its connection to `D_i` is a finite pushforward, not
measure theory. Independence across players (A3) is assumed. `D_i` does not read `M_i`: the
§5.7 conditions, not `D_i`, characterize the equilibrium mix.

## Reproduce

```sh
lake exe cache get    # Mathlib build files, first time only
lake build            # 8,786 jobs (all of Econlib); prints the axiom audit
lake env leanchecker --fresh EconlibMatchingPennies   # optional full kernel replay
```

The first build compiles all of Econlib (about 5.5 min here), because the Econlib example
imports `Econlib` and `Mathlib` whole. `.lake/` (ignored) holds about 8.5 GB.
