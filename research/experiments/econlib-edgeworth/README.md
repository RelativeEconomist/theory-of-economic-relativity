# Econlib Edgeworth box ↔ TER §§5.1, 5.3, 5.7

A minimal correspondence between Econlib's verified Cobb–Douglas exchange equilibrium and
TER v0.6.0, with TER's interfaces unchanged. It tests whether TER can represent consumer
optimization and market clearing jointly determining prices and allocations.

## Sources

- Econlib `d7bd9477476cade1c6695c8891746048ceddc52f`,
  `EconlibExamples/Equilibrium/CobbDouglasEdgeworth.lean` (SHA-256 `0a1e777c…7593`). Reused:
  `edgeworth_unique`, `edgeworth_price_ray_isEquilibrium`, `edgeworth_aggregateExcess_zero`,
  `Economy.demand_eq_singleton_of_cobbDouglas`. Before implementation, all 13 imported results
  were audited (standard axioms only) and the closure was replayed with `leanchecker --fresh`.
- TER: `../ter-flagship-1/TERFlagship1/TER.lean`, compiled in place (`DecisionProcess`, `realize`).

## Mapping

| TER | Here |
|---|---|
| `G_a`, `V_a` | Cobb–Douglas tastes `cdU`; `V = cdU.uTotal` |
| `M_a` | the positive candidate price `p` available before selection and the consumer's known own endowment |
| `F̂_a` | Econlib's budget set at `p` and own endowment wealth |
| `D_a`, `C_a` | any maximizing `TER.DecisionProcess`; `Dstar` is one |
| `F` | objective endowments `(2,1)`, `(1,2)` |
| joint `R` | aggregate excess demand of the selected bundles over `F` (a record, not a trade) |
| §5.7 | candidates `(p, C)`: price admissible, every `C_a` optimal, `R` clears (free-goods form) |

## Verified results

| Theorem | Statement |
|---|---|
| `demand_eq` | Each consumer's argmax over `F̂_a` is Econlib's closed-form demand. |
| `Dstar_maximizes` | A maximizing decision process exists, so the hypothesis is not vacuous. |
| `equilibrium_iff_walrasian` | The TER §5.7 conditions hold iff `(p, C)` is an Econlib Walrasian equilibrium. |
| `equilibrium_iff_ray` | The TER equilibrium set is exactly prices `t•(1,1)`, `t > 0`, with `(3/2, 3/2)` each. |
| `selection_eq_equilibrium` | At an equilibrium price, every maximizing `D_a` selects the equilibrium bundle. |
| `equilibrium_realization` | At equilibrium, `R`'s excess demand is exactly zero. |
| `budget_feasible_not_clearing` | Budget-feasible choices can violate the objective endowment: individual feasibility ≠ clearing. |

All depend only on `propext`, `Classical.choice`, `Quot.sound`; the full closure passes
`leanchecker --fresh`.

## Scope and limits

- **`R` is a record, not a market.** It computes aggregate excess demand for any supplied
  profile of selections, on or off equilibrium. It does not execute or record transfers, and
  no trading, rationing or delivery rule is modelled.
- **Common price before choice.** Each consumer's `M_a` holds the same candidate price `p`
  as a supplied input before selection.
- **Prices are determined, not adjusted.** The §5.7 conditions determine equilibrium relative
  prices (the ray `t•(1,1)`). The analyst solves them without an institutional clearing rule,
  and no price-adjustment process is modelled.
- **Affordability is not clearing.** Individual affordability alone does not imply market
  clearing (`budget_feasible_not_clearing`).
- **No misperception.** Perceived budgets are correct by construction: price and endowment are
  observed exactly.

## Reproduce

```sh
lake exe cache get    # Mathlib build files, first time only
lake build            # 8,786 jobs; prints the axiom audit
lake env leanchecker --fresh EconlibEdgeworth   # optional full kernel replay (~22 min)
```

The first build compiles all of Econlib, because the example imports `Econlib` and `Mathlib`
whole. `.lake/` (ignored) holds about 8.5 GB.
