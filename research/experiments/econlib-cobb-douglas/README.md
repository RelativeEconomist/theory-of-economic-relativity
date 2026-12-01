# Econlib Cobb–Douglas ↔ TER Model 5.1

**Status: completed, kernel-verified.** A minimal correspondence between an existing
Econlib theorem and the TER v0.6.0 `DecisionProcess` interface, used unchanged.

## Imported theorem

Econlib `d7bd9477476cade1c6695c8891746048ceddc52f`, `Econlib/Equilibrium/CobbDouglasDemand.lean`
(SHA-256 `45b389b2…0d754`):

```lean
theorem CobbDouglasUtility.argmaxRel_budgetSetAt (cd : CobbDouglasUtility L) (hL : 0 < L)
    {p : Fin L → ℝ} {w : ℝ} (hp : ∀ l, 0 < p l) (hw : 0 < w) :
    argmaxRel (preferenceOfRealUtility cd.uTotal) (budgetSetAt p w)
      = {fun l => (cd.α l / ∑ i, cd.α i) * w / p l}
```

It is applied directly in `argmax_eq` and is not reproved. TER's interface is
`research/experiments/ter-flagship-1/TERFlagship1/TER.lean` (SHA-256 `5dcb27bc…e2df`),
compiled in place.

## Mapping (§5.1)

| TER | Here |
|---|---|
| `𝒜` | `Bundle L = Fin L → ℝ` |
| `G` | `AgentSide.G : CobbDouglasUtility L` (tastes `α > 0`) |
| `M` | `AgentSide.M : Perceived L` (perceived `p > 0`, `w > 0`) |
| `F̂` | `Fhat`: perceived budget set; reads `M` only |
| `V` | `V b = b.G.uTotal` |
| `H`, `u^D` | single period; no draw (deterministic rule) |
| `D` | any `TER.DecisionProcess` satisfying `Maximizes`; `Dstar` is one |
| `C` | `(D b).val` |
| `F` | `Actual L` (actual `p`, `w`); never an input to `D`; `ObjFeasible` |

Assumptions E1–E5 (header of `EconlibCobbDouglas.lean`): `0 < L`; `α l > 0`; perceived
`p l > 0`; perceived `w > 0`; nonnegative bundles within the perceived budget.

## Verified results

| Theorem | Statement |
|---|---|
| `argmax_eq` | Econlib's argmax over `F̂` is `{demand b}`. |
| `Dstar_maximizes` | A maximizing `DecisionProcess` exists (`Dstar`), so the hypothesis below is not vacuous. |
| `selection_eq_demand` | Every maximizing `D` selects Econlib's demand bundle. |
| `selection_optimal_unique` | The selection is in `F̂`, weakly preferred to all of `F̂`, and the only such bundle. |
| `selection_objectively_affordable` | If perceived `p`, `w` equal actual `p`, `w`, the selection is objectively affordable (any `D`). |
| `misperception_unaffordable` | With wealth overestimated (2 against 1), every maximizing selection is unaffordable. |

Each depends only on `propext`, `Classical.choice` and `Quot.sound`.
`leanchecker --fresh` replays the whole import closure (exit 0, about 6.5 minutes).

## What this does and does not show

**Proven:** for this one consumer problem, TER's selection boundary admits Econlib's
utility-maximizing rule, which selects Marshallian demand. Correct perception guarantees
objective affordability. At the correct prices, underestimating wealth also leaves every
perceived-feasible choice objectively affordable.

**Untested:** whether TER's interface eases or improves economic modelling generally.
Not exercised: strategic interaction, beliefs about others, stochastic choice, Models 5.2–5.7,
and valuation that depends on `M` or `H`. The theorem's mathematics is Econlib's alone.

## Reproduce

Requires elan. Lean `v4.29.0` is pinned in `lean-toolchain`; all 11 dependencies are pinned by
commit in `lake-manifest.json`.

```sh
lake exe cache get      # Mathlib build files, first time only
lake build              # 3,323 jobs; prints the axiom audit for each theorem
lake env leanchecker --fresh EconlibCobbDouglas   # optional full kernel replay
```

**Footprint:** six tracked files (about 11 KB). The ignored `.lake/` cache is about 7.4 GB
(Mathlib 6.6 GB), plus about 2.5 GB for the toolchain.
